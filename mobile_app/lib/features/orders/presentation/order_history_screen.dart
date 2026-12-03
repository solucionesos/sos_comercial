import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import 'order_screen.dart';

final customerOrderHistoryProvider =
    StreamProvider.family<List<OrderHistoryData>, int>((ref, partnerId) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.orderHistory)
        ..where((t) => t.partnerId.equals(partnerId))
        ..orderBy([(t) => OrderingTerm.desc(t.dateOrder), (t) => OrderingTerm.desc(t.id)]))
      .watch();
});

class OrderHistoryScreen extends ConsumerStatefulWidget {
  final Customer customer;

  const OrderHistoryScreen({super.key, required this.customer});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  bool _refreshing = false;
  String? _syncError;

  @override
  void initState() {
    super.initState();
    _refreshFromOdoo();
  }

  Future<void> _refreshFromOdoo() async {
    final session = ref.read(sessionControllerProvider);
    if (session.license == null || session.accessToken == null) return;

    setState(() {
      _refreshing = true;
      _syncError = null;
    });

    try {
      final api = ref.read(apiClientProvider);
      final resp = await api.getOdoo(
        odooBaseUrl: session.license!.odoo.baseUrl,
        database: session.license!.odoo.database,
        accessToken: session.accessToken!,
        path: '/api/v2/sos-comercial/customers/${widget.customer.id}/orders',
        queryParameters: {'limit': 15},
      );
      final list = (resp.data as List).cast<Map<String, dynamic>>();
      final db = ref.read(appDatabaseProvider);

      await db.transaction(() async {
        await (db.delete(db.orderHistory)
              ..where((t) => t.partnerId.equals(widget.customer.id)))
            .go();
        if (list.isNotEmpty) {
          await db.batch((batch) {
            batch.insertAll(
              db.orderHistory,
              list.map((m) => OrderHistoryCompanion.insert(
                    id: Value((m['id'] as num).toInt()),
                    partnerId: widget.customer.id,
                    name: (m['name'] ?? '').toString(),
                    dateOrder: Value(m['date_order']?.toString()),
                    state: Value((m['state'] ?? 'sale').toString()),
                    stateLabel: Value((m['state_label'] ?? 'Confirmado').toString()),
                    amountTotal: Value((m['amount_total'] as num?)?.toDouble() ?? 0.0),
                    linesJson: Value(jsonEncode(m['lines'] ?? const [])),
                  )),
            );
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _syncError = 'Modo offline: mostrando último histórico guardado.');
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Color _stateColor(String state) {
    switch (state) {
      case 'sale':
      case 'done':
        return Colors.green.shade700;
      case 'draft':
      case 'sent':
        return Colors.orange.shade800;
      case 'cancel':
        return Colors.red.shade700;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(customerOrderHistoryProvider(widget.customer.id));
    final session = ref.watch(sessionControllerProvider);
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de Compras'),
        actions: [
          IconButton(
            tooltip: 'Actualizar desde Odoo',
            onPressed: _refreshing ? null : _refreshFromOdoo,
            icon: _refreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: colors.secondary.withOpacity(0.08),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.customer.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                if (_syncError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _syncError!,
                      style: TextStyle(fontSize: 12, color: Colors.orange.shade900),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ordersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error cargando histórico: $err')),
              data: (orders) {
                if (orders.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _refreshing
                            ? 'Consultando pedidos en Odoo...'
                            : 'Este cliente aún no tiene pedidos registrados.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: orders.length,
                  itemBuilder: (_, idx) {
                    final order = orders[idx];
                    final rawLines = (jsonDecode(order.linesJson) as List)
                        .cast<Map<String, dynamic>>();
                    final dateShort = (order.dateOrder ?? '').length >= 10
                        ? order.dateOrder!.substring(0, 10)
                        : '';
                    final stColor = _stateColor(order.state);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                order.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: stColor.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                order.stateLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: stColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$dateShort · ${rawLines.length} productos',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                              ),
                              Text(
                                '$symbol${fmt.format(order.amountTotal)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        children: [
                          const Divider(),
                          ...rawLines.map((l) {
                            final qty = (l['quantity'] as num?)?.toDouble() ?? 0.0;
                            final sub = (l['subtotal'] as num?)?.toDouble() ?? 0.0;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${l['product_name'] ?? ''}',
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                  Text(
                                    'x${fmt.format(qty)}  $symbol${fmt.format(sub)}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: rawLines.isEmpty
                                  ? null
                                  : () {
                                      context.push(
                                        '/orders',
                                        extra: OrderScreenArgs(
                                          customer: widget.customer,
                                          prefillLines: rawLines,
                                        ),
                                      );
                                    },
                              icon: const Icon(Icons.replay_rounded, size: 18),
                              label: const Text('Repetir Pedido en Carrito'),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
