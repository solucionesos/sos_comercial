import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../config/license_models.dart';
import '../database/app_database.dart';
import '../network/api_client.dart';

class SyncResult {
  final int pushedOk;
  final int pushedFailed;
  final Map<String, int> pulledCounts;

  const SyncResult({
    required this.pushedOk,
    required this.pushedFailed,
    required this.pulledCounts,
  });
}

class OutboxSyncService {
  final AppDatabase _db;
  final ApiClient _api;

  OutboxSyncService(this._db, this._api);

  /// Encola una transacción offline con UUID v4 para envío idempotente.
  Future<String> enqueue({
    required String entityType,
    required String summaryTitle,
    required Map<String, dynamic> payload,
    String? dependsOnUuid,
    String? existingUuid,
  }) async {
    final uuid = existingUuid ?? const Uuid().v4();
    final enrichedPayload = <String, dynamic>{
      'client_uuid': uuid,
      ...payload,
    };

    await _db.into(_db.outboxQueue).insert(
          OutboxQueueCompanion.insert(
            clientUuid: uuid,
            entityType: entityType,
            summaryTitle: Value(summaryTitle),
            dependsOnUuid: Value(dependsOnUuid),
            payloadJson: jsonEncode(enrichedPayload),
            status: const Value('pending'),
          ),
        );
    return uuid;
  }

  /// Ejecuta sincronización completa: 1) Push Outbox en cascada, 2) Pull maestros habilitados.
  Future<SyncResult> syncAll({
    required LicenseProfile license,
    required String accessToken,
    bool forceFullPull = false,
  }) async {
    final pushStats = await pushOutbox(license: license, accessToken: accessToken);
    final pullStats = await pullMasters(
      license: license,
      accessToken: accessToken,
      forceFull: forceFullPull,
    );
    return SyncResult(
      pushedOk: pushStats.ok,
      pushedFailed: pushStats.failed,
      pulledCounts: pullStats,
    );
  }

  Future<({int ok, int failed})> pushOutbox({
    required LicenseProfile license,
    required String accessToken,
  }) async {
    int okCount = 0;
    int failCount = 0;

    // Orden estricto de dependencias relacionales
    const order = ['customer', 'order', 'payment', 'visit'];

    for (final entityType in order) {
      final items = await (_db.select(_db.outboxQueue)
            ..where(
              (t) =>
                  t.entityType.equals(entityType) &
                  t.status.isNotValue('synced'),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

      for (final item in items) {
        final payload = Map<String, dynamic>.from(
          jsonDecode(item.payloadJson) as Map,
        );

        // Resolver dependencia (por ejemplo, visita que depende de pedido/recaudo offline)
        if (item.dependsOnUuid != null && item.dependsOnUuid!.isNotEmpty) {
          final parent = await (_db.select(_db.outboxQueue)
                ..where((t) => t.clientUuid.equals(item.dependsOnUuid!)))
              .getSingleOrNull();
          if (parent == null || parent.status != 'synced' || parent.remoteId == null) {
            failCount++;
            continue;
          }
          if (parent.entityType == 'order') {
            payload['order_id'] = parent.remoteId;
          } else if (parent.entityType == 'payment') {
            payload['payment_id'] = parent.remoteId;
          } else if (parent.entityType == 'customer') {
            payload['partner_id'] = parent.remoteId;
          }
        }

        final path = _endpointForEntity(entityType);
        try {
          final resp = await _api.postOdoo(
            odooBaseUrl: license.odoo.baseUrl,
            database: license.odoo.database,
            accessToken: accessToken,
            path: path,
            data: payload,
          );
          final data = Map<String, dynamic>.from(resp.data as Map);
          final remoteId = (data['id'] as num?)?.toInt();

          await (_db.update(_db.outboxQueue)..where((t) => t.id.equals(item.id))).write(
            OutboxQueueCompanion(
              status: const Value('synced'),
              remoteId: Value(remoteId),
              lastError: const Value(null),
              attempts: Value(item.attempts + 1),
              updatedAt: Value(DateTime.now()),
            ),
          );
          okCount++;
        } catch (e) {
          await (_db.update(_db.outboxQueue)..where((t) => t.id.equals(item.id))).write(
            OutboxQueueCompanion(
              status: const Value('error'),
              lastError: Value(e.toString()),
              attempts: Value(item.attempts + 1),
              updatedAt: Value(DateTime.now()),
            ),
          );
          failCount++;
        }
      }
    }

    return (ok: okCount, failed: failCount);
  }

  Future<Map<String, int>> pullMasters({
    required LicenseProfile license,
    required String accessToken,
    bool forceFull = false,
  }) async {
    final counts = <String, int>{};
    final modules = license.modules;

    if (modules.catalog) {
      counts['products'] = await _pullCatalog(license, accessToken, forceFull);
    }
    if (modules.pricelists) {
      counts['pricelists'] = await _pullPricelists(license, accessToken);
    }
    if (modules.customers) {
      counts['customers'] = await _pullCustomers(license, accessToken, forceFull);
    }
    if (modules.paymentsPortfolio) {
      counts['invoices'] = await _pullInvoices(license, accessToken, forceFull);
      counts['payment_methods'] = await _pullPaymentMethods(license, accessToken);
    }
    if (modules.visitsGps) {
      counts['concepts'] = await _pullConcepts(license, accessToken);
    }
    if (modules.routes) {
      counts['routes'] = await _pullRoutes(license, accessToken);
    }
    return counts;
  }

  Future<String?> _getLastSync(String key) async {
    final row = await (_db.select(_db.syncMetadata)
          ..where((t) => t.entityKey.equals(key)))
        .getSingleOrNull();
    return row?.lastSyncedAt;
  }

  Future<void> _setLastSync(String key, String? serverTime, int count) async {
    await _db.into(_db.syncMetadata).insertOnConflictUpdate(
          SyncMetadataCompanion(
            entityKey: Value(key),
            lastSyncedAt: Value(serverTime),
            lastCount: Value(count),
          ),
        );
  }

  Future<int> _pullCatalog(LicenseProfile lic, String token, bool forceFull) async {
    final updatedSince = forceFull ? null : await _getLastSync('catalog');
    int offset = 0;
    const limit = 200;
    int totalSynced = 0;
    String? serverTime;

    while (true) {
      final resp = await _api.getOdoo(
        odooBaseUrl: lic.odoo.baseUrl,
        database: lic.odoo.database,
        accessToken: token,
        path: '/api/v2/sos-comercial/catalog',
        queryParameters: {
          'limit': limit,
          'offset': offset,
          if (updatedSince != null) 'updated_since': updatedSince,
        },
      );
      serverTime = resp.meta['server_time']?.toString();
      final list = (resp.data as List).cast<Map<String, dynamic>>();

      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          _db.products,
          list.map((m) => ProductsCompanion(
                id: Value((m['id'] as num).toInt()),
                productTmplId: Value((m['product_tmpl_id'] as num?)?.toInt()),
                name: Value((m['name'] ?? '').toString()),
                defaultCode: Value((m['default_code'] ?? '').toString()),
                barcode: Value((m['barcode'] ?? '').toString()),
                listPrice: Value((m['list_price'] as num?)?.toDouble() ?? 0.0),
                qtyAvailable: Value((m['qty_available'] as num?)?.toDouble() ?? 0.0),
                uomName: Value((m['uom_name'] ?? 'Und').toString()),
                categoryId: Value((m['category_id'] as num?)?.toInt()),
                categoryName: Value((m['category_name'] ?? 'General').toString()),
                taxesJson: Value(jsonEncode(m['taxes'] ?? const [])),
                hasImage: Value(m['has_image'] == true),
                imageUrl: Value(m['image_url']?.toString()),
                active: Value(m['active'] != false),
                writeDate: Value(m['write_date']?.toString()),
              )),
        );
      });

      totalSynced += list.length;
      if (resp.meta['has_more'] != true || list.isEmpty) break;
      offset += list.length;
    }

    await _setLastSync('catalog', serverTime, totalSynced);
    return totalSynced;
  }

  Future<int> _pullPricelists(LicenseProfile lic, String token) async {
    final resp = await _api.getOdoo(
      odooBaseUrl: lic.odoo.baseUrl,
      database: lic.odoo.database,
      accessToken: token,
      path: '/api/v2/sos-comercial/pricelists',
    );
    final list = (resp.data as List).cast<Map<String, dynamic>>();
    await _db.transaction(() async {
      await _db.delete(_db.pricelists).go();
      await _db.batch((batch) {
        batch.insertAll(
          _db.pricelists,
          list.map((m) => PricelistsCompanion.insert(
                id: Value((m['id'] as num).toInt()),
                name: (m['name'] ?? '').toString(),
                currencyName: Value((m['currency_name'] ?? 'COP').toString()),
                itemsJson: Value(jsonEncode(m['items'] ?? const [])),
              )),
        );
      });
    });
    await _setLastSync('pricelists', resp.meta['server_time']?.toString(), list.length);
    return list.length;
  }

  Future<int> _pullCustomers(LicenseProfile lic, String token, bool forceFull) async {
    final updatedSince = forceFull ? null : await _getLastSync('customers');
    int offset = 0;
    const limit = 200;
    int totalSynced = 0;
    String? serverTime;

    while (true) {
      final resp = await _api.getOdoo(
        odooBaseUrl: lic.odoo.baseUrl,
        database: lic.odoo.database,
        accessToken: token,
        path: '/api/v2/sos-comercial/customers',
        queryParameters: {
          'limit': limit,
          'offset': offset,
          if (updatedSince != null) 'updated_since': updatedSince,
        },
      );
      serverTime = resp.meta['server_time']?.toString();
      final list = (resp.data as List).cast<Map<String, dynamic>>();

      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          _db.customers,
          list.map((m) => CustomersCompanion(
                id: Value((m['id'] as num).toInt()),
                name: Value((m['name'] ?? '').toString()),
                vat: Value((m['vat'] ?? '').toString()),
                phone: Value((m['phone'] ?? '').toString()),
                mobile: Value((m['mobile'] ?? '').toString()),
                email: Value((m['email'] ?? '').toString()),
                street: Value((m['street'] ?? '').toString()),
                city: Value((m['city'] ?? '').toString()),
                pricelistId: Value((m['pricelist_id'] as num?)?.toInt()),
                paymentTermName: Value((m['payment_term_name'] ?? '').toString()),
                creditLimit: Value((m['credit_limit'] as num?)?.toDouble() ?? 0.0),
                totalDue: Value((m['total_due'] as num?)?.toDouble() ?? 0.0),
                overdueAmount: Value((m['overdue_amount'] as num?)?.toDouble() ?? 0.0),
                latitude: Value((m['latitude'] as num?)?.toDouble() ?? 0.0),
                longitude: Value((m['longitude'] as num?)?.toDouble() ?? 0.0),
                active: Value(m['active'] != false),
                writeDate: Value(m['write_date']?.toString()),
              )),
        );
      });

      totalSynced += list.length;
      if (resp.meta['has_more'] != true || list.isEmpty) break;
      offset += list.length;
    }

    await _setLastSync('customers', serverTime, totalSynced);
    return totalSynced;
  }

  Future<int> _pullInvoices(LicenseProfile lic, String token, bool forceFull) async {
    int offset = 0;
    const limit = 200;
    final allRows = <InvoicesCompanion>[];
    String? serverTime;

    while (true) {
      final resp = await _api.getOdoo(
        odooBaseUrl: lic.odoo.baseUrl,
        database: lic.odoo.database,
        accessToken: token,
        path: '/api/v2/sos-comercial/invoices',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      serverTime = resp.meta['server_time']?.toString();
      final list = (resp.data as List).cast<Map<String, dynamic>>();
      for (final m in list) {
        allRows.add(
          InvoicesCompanion.insert(
            id: Value((m['id'] as num).toInt()),
            name: (m['name'] ?? '').toString(),
            partnerId: (m['partner_id'] as num).toInt(),
            invoiceDate: Value(m['invoice_date']?.toString()),
            invoiceDateDue: Value(m['invoice_date_due']?.toString()),
            amountTotal: Value((m['amount_total'] as num?)?.toDouble() ?? 0.0),
            amountResidual: Value((m['amount_residual'] as num?)?.toDouble() ?? 0.0),
            daysOverdue: Value((m['days_overdue'] as num?)?.toInt() ?? 0),
            state: Value((m['state'] ?? 'not_paid').toString()),
            writeDate: Value(m['write_date']?.toString()),
          ),
        );
      }
      if (resp.meta['has_more'] != true || list.isEmpty) break;
      offset += list.length;
    }

    await _db.transaction(() async {
      await _db.delete(_db.invoices).go();
      if (allRows.isNotEmpty) {
        await _db.batch((batch) => batch.insertAll(_db.invoices, allRows));
      }
    });
    await _setLastSync('invoices', serverTime, allRows.length);
    return allRows.length;
  }

  Future<int> _pullConcepts(LicenseProfile lic, String token) async {
    final resp = await _api.getOdoo(
      odooBaseUrl: lic.odoo.baseUrl,
      database: lic.odoo.database,
      accessToken: token,
      path: '/api/v2/sos-comercial/concepts',
    );
    final list = (resp.data as List).cast<Map<String, dynamic>>();
    await _db.transaction(() async {
      await _db.delete(_db.visitConcepts).go();
      await _db.batch((batch) {
        batch.insertAll(
          _db.visitConcepts,
          list.map((m) => VisitConceptsCompanion.insert(
                id: Value((m['id'] as num).toInt()),
                name: (m['name'] ?? '').toString(),
                actionType: Value((m['action_type'] ?? 'note').toString()),
                requiresPhoto: Value(m['requires_photo'] == true),
                requiresNotes: Value(m['requires_notes'] == true),
                sequence: Value((m['sequence'] as num?)?.toInt() ?? 10),
                active: Value(m['active'] != false),
              )),
        );
      });
    });
    await _setLastSync('concepts', resp.meta['server_time']?.toString(), list.length);
    return list.length;
  }

  Future<int> _pullPaymentMethods(LicenseProfile lic, String token) async {
    final resp = await _api.getOdoo(
      odooBaseUrl: lic.odoo.baseUrl,
      database: lic.odoo.database,
      accessToken: token,
      path: '/api/v2/sos-comercial/payment-methods',
    );
    final list = (resp.data as List).cast<Map<String, dynamic>>();
    await _db.transaction(() async {
      await _db.delete(_db.paymentMethods).go();
      await _db.batch((batch) {
        batch.insertAll(
          _db.paymentMethods,
          list.map((m) => PaymentMethodsCompanion.insert(
                id: Value((m['id'] as num).toInt()),
                name: (m['name'] ?? '').toString(),
                type: Value((m['type'] ?? 'cash').toString()),
              )),
        );
      });
    });
    await _setLastSync('payment_methods', resp.meta['server_time']?.toString(), list.length);
    return list.length;
  }

  Future<int> _pullRoutes(LicenseProfile lic, String token) async {
    final resp = await _api.getOdoo(
      odooBaseUrl: lic.odoo.baseUrl,
      database: lic.odoo.database,
      accessToken: token,
      path: '/api/v2/sos-comercial/routes',
    );
    final list = (resp.data as List).cast<Map<String, dynamic>>();
    await _db.transaction(() async {
      await _db.delete(_db.routeStops).go();
      if (list.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.routeStops,
            list.map((m) => RouteStopsCompanion.insert(
                  id: Value((m['id'] as num).toInt()),
                  routeId: (m['route_id'] as num).toInt(),
                  routeName: (m['route_name'] ?? '').toString(),
                  dayOfWeek: (m['day_of_week'] as num).toInt(),
                  sequence: Value((m['sequence'] as num?)?.toInt() ?? 1),
                  partnerId: (m['partner_id'] as num).toInt(),
                  notes: Value((m['notes'] ?? '').toString()),
                )),
          );
        });
      }
    });
    await _setLastSync('routes', resp.meta['server_time']?.toString(), list.length);
    return list.length;
  }

  String _endpointForEntity(String entityType) {
    switch (entityType) {
      case 'customer':
        return '/api/v2/sos-comercial/customers';
      case 'order':
        return '/api/v2/sos-comercial/orders';
      case 'payment':
        return '/api/v2/sos-comercial/payments';
      case 'visit':
        return '/api/v2/sos-comercial/visits';
      default:
        throw ArgumentError('Tipo de entidad Outbox no soportado: $entityType');
    }
  }
}
