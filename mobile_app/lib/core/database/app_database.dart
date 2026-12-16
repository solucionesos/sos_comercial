import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Products extends Table {
  IntColumn get id => integer()();
  IntColumn get productTmplId => integer().nullable()();
  TextColumn get name => text()();
  TextColumn get defaultCode => text().withDefault(const Constant(''))();
  TextColumn get barcode => text().withDefault(const Constant(''))();
  RealColumn get listPrice => real().withDefault(const Constant(0.0))();
  RealColumn get qtyAvailable => real().withDefault(const Constant(0.0))();
  TextColumn get uomName => text().withDefault(const Constant('Und'))();
  IntColumn get categoryId => integer().nullable()();
  TextColumn get categoryName => text().withDefault(const Constant('General'))();
  TextColumn get taxesJson => text().withDefault(const Constant('[]'))();
  BoolColumn get hasImage => boolean().withDefault(const Constant(false))();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  TextColumn get writeDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Pricelists extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get currencyName => text().withDefault(const Constant('COP'))();
  TextColumn get itemsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Customers extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get vat => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get mobile => text().withDefault(const Constant(''))();
  TextColumn get email => text().withDefault(const Constant(''))();
  TextColumn get street => text().withDefault(const Constant(''))();
  TextColumn get city => text().withDefault(const Constant(''))();
  IntColumn get pricelistId => integer().nullable()();
  TextColumn get paymentTermName => text().withDefault(const Constant(''))();
  RealColumn get creditLimit => real().withDefault(const Constant(0.0))();
  RealColumn get totalDue => real().withDefault(const Constant(0.0))();
  RealColumn get overdueAmount => real().withDefault(const Constant(0.0))();
  RealColumn get latitude => real().withDefault(const Constant(0.0))();
  RealColumn get longitude => real().withDefault(const Constant(0.0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  TextColumn get writeDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Invoices extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  IntColumn get partnerId => integer()();
  TextColumn get invoiceDate => text().nullable()();
  TextColumn get invoiceDateDue => text().nullable()();
  RealColumn get amountTotal => real().withDefault(const Constant(0.0))();
  RealColumn get amountResidual => real().withDefault(const Constant(0.0))();
  IntColumn get daysOverdue => integer().withDefault(const Constant(0))();
  TextColumn get state => text().withDefault(const Constant('not_paid'))();
  TextColumn get writeDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class VisitConcepts extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get actionType => text().withDefault(const Constant('note'))();
  BoolColumn get requiresPhoto => boolean().withDefault(const Constant(false))();
  BoolColumn get requiresNotes => boolean().withDefault(const Constant(false))();
  IntColumn get sequence => integer().withDefault(const Constant(10))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class PaymentMethods extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get type => text().withDefault(const Constant('cash'))();

  @override
  Set<Column> get primaryKey => {id};
}

class RouteStops extends Table {
  IntColumn get id => integer()();
  IntColumn get routeId => integer()();
  TextColumn get routeName => text()();
  // 0 = Lunes ... 6 = Domingo
  IntColumn get dayOfWeek => integer()();
  IntColumn get sequence => integer().withDefault(const Constant(1))();
  IntColumn get partnerId => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

class OrderHistory extends Table {
  IntColumn get id => integer()();
  IntColumn get partnerId => integer()();
  TextColumn get name => text()();
  TextColumn get dateOrder => text().nullable()();
  TextColumn get state => text().withDefault(const Constant('sale'))();
  TextColumn get stateLabel => text().withDefault(const Constant('Confirmado'))();
  RealColumn get amountTotal => real().withDefault(const Constant(0.0))();
  TextColumn get linesJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

class OutboxQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get clientUuid => text().unique()();
  // 'customer' | 'order' | 'payment' | 'visit'
  TextColumn get entityType => text()();
  TextColumn get summaryTitle => text().withDefault(const Constant(''))();
  TextColumn get dependsOnUuid => text().nullable()();
  TextColumn get payloadJson => text()();
  // 'pending' | 'synced' | 'error'
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get remoteId => integer().nullable()();
  TextColumn get lastError => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class SyncMetadata extends Table {
  TextColumn get entityKey => text()();
  TextColumn get lastSyncedAt => text().nullable()();
  IntColumn get lastCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {entityKey};
}

class StoreCarts extends Table {
  TextColumn get localUuid => text()();
  TextColumn get label => text()();
  IntColumn get partnerId => integer().nullable()();
  TextColumn get partnerName => text().withDefault(const Constant('Consumidor Final'))();
  DateTimeColumn get startedAt => dateTime().withDefault(currentDateAndTime)();
  // 'active' | 'sent' | 'abandoned'
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get odooOrderName => text().nullable()();
  IntColumn get odooOrderId => integer().nullable()();
  RealColumn get totalAmount => real().withDefault(const Constant(0.0))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {localUuid};
}

class StoreCartLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cartUuid => text()();
  IntColumn get productId => integer()();
  TextColumn get productName => text()();
  TextColumn get defaultCode => text().withDefault(const Constant(''))();
  TextColumn get barcode => text().withDefault(const Constant(''))();
  RealColumn get quantity => real().withDefault(const Constant(1.0))();
  RealColumn get unitPrice => real().withDefault(const Constant(0.0))();
  RealColumn get discount => real().withDefault(const Constant(0.0))();
  RealColumn get taxPercent => real().withDefault(const Constant(0.0))();
}

@DriftDatabase(
  tables: [
    Products,
    Pricelists,
    Customers,
    Invoices,
    VisitConcepts,
    PaymentMethods,
    RouteStops,
    OrderHistory,
    OutboxQueue,
    SyncMetadata,
    StoreCarts,
    StoreCartLines,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(routeStops);
          }
          if (from < 3) {
            await m.createTable(orderHistory);
          }
          if (from < 4) {
            await m.createTable(storeCarts);
            await m.createTable(storeCartLines);
          }
        },
      );

  Future<void> clearAllBusinessData() async {
    await transaction(() async {
      await delete(products).go();
      await delete(pricelists).go();
      await delete(customers).go();
      await delete(invoices).go();
      await delete(visitConcepts).go();
      await delete(paymentMethods).go();
      await delete(routeStops).go();
      await delete(orderHistory).go();
      await delete(syncMetadata).go();
      await delete(storeCartLines).go();
      await delete(storeCarts).go();
    });
  }

  Stream<int> watchPendingOutboxCount() {
    final query = select(outboxQueue)..where((t) => t.status.isNotValue('synced'));
    return query.watch().map((rows) => rows.length);
  }

  Stream<List<OutboxQueueData>> watchOutboxItems() {
    return (select(outboxQueue)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'sos_comercial_v2.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
