import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/update/app_update_service.dart';
import 'store_order_ticket_screen.dart';

final activeStoreCartsProvider = StreamProvider<List<StoreCart>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.storeCarts)
        ..where((t) => t.status.equals('active'))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();
});

final sentStoreCartsTodayProvider = StreamProvider<List<StoreCart>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  return (db.select(db.storeCarts)
        ..where((t) =>
            t.status.equals('sent') &
            t.updatedAt.isBiggerOrEqualValue(startOfDay))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();
});

class StoreHomeScreen extends ConsumerStatefulWidget {
  const StoreHomeScreen({super.key});

  @override
  ConsumerState<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends ConsumerState<StoreHomeScreen> {
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(sessionControllerProvider.notifier).refreshAppPolicy();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(sessionControllerProvider);
      AppUpdateService.checkAndPrompt(
        context,
        licenseServerUrl: session.licenseServerUrl,
        fallbackInfo: session.license?.appUpdate,
      );
    });
  }

  Future<void> _syncMasters() async {
    final session = ref.read(sessionControllerProvider);
    if (session.license == null || session.accessToken == null) return;
    setState(() => _syncing = true);
    try {
      await ref.read(outboxSyncServiceProvider).syncAll(
            license: session.license!,
            accessToken: session.accessToken!,
          );
      await ref.read(sessionControllerProvider.notifier).refreshAppPolicy();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Catálogo y configuración sincronizados.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al sincronizar: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _createNewAttention() async {
    final db = ref.read(appDatabaseProvider);
    final session = ref.read(sessionControllerProvider);
    final storePolicy = session.appPolicy.store;
    final activeCount = ref.read(activeStoreCartsProvider).valueOrNull?.length ?? 0;

    final uuid = const Uuid().v4();
    final label = 'Cliente #${activeCount + 1}';

    await db.into(db.storeCarts).insert(StoreCartsCompanion.insert(
          localUuid: uuid,
          label: label,
          partnerId: Value(storePolicy.defaultPartnerId),
          partnerName: Value(storePolicy.defaultPartnerName),
          startedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ));

    if (mounted) {
      context.push('/store/cart/$uuid');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final activeCartsAsync = ref.watch(activeStoreCartsProvider);
    final sentTodayAsync = ref.watch(sentStoreCartsTodayProvider);
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final isHybrid = session.user?.advisorMode == 'hybrid';
    final colors = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(session.activeBranding.appTitle, style: const TextStyle(fontSize: 16)),
              const Text(
                'Modo Asesor en Tienda',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.normal),
              ),
            ],
          ),
          actions: [
            if (isHybrid)
              IconButton(
                tooltip: 'Cambiar a Modo Calle',
                onPressed: () => context.go('/dashboard'),
                icon: const Icon(Icons.directions_car_outlined),
              ),
            IconButton(
              tooltip: 'Sincronizar catálogo',
              onPressed: _syncing ? null : _syncMasters,
              icon: _syncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded),
            ),
            IconButton(
              tooltip: 'Buscar actualización',
              onPressed: () => AppUpdateService.checkAndPrompt(
                context,
                licenseServerUrl: session.licenseServerUrl,
                fallbackInfo: session.license?.appUpdate,
                manualCheck: true,
              ),
              icon: const Icon(Icons.system_update_outlined),
            ),
            IconButton(
              tooltip: 'Cerrar sesión',
              onPressed: () async {
                await ref.read(sessionControllerProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.shopping_bag_outlined), text: 'En Atención'),
              Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Enviados Hoy'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _createNewAttention,
          icon: const Icon(Icons.add_shopping_cart_rounded),
          label: const Text('Nueva Atención'),
        ),
        body: TabBarView(
          children: [
            // TAB 1: Carritos activos en atención
            activeCartsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (carts) {
                if (carts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.storefront_rounded,
                            size: 64,
                            color: colors.primary.withOpacity(0.5),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Sin clientes en atención ahora',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Presiona "Nueva Atención" cuando empieces a acompañar a un cliente en la tienda.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
                  itemCount: carts.length,
                  itemBuilder: (_, idx) {
                    final cart = carts[idx];
                    final mins = DateTime.now().difference(cart.startedAt).inMinutes;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.primary.withOpacity(0.15),
                          foregroundColor: colors.primary,
                          child: const Icon(Icons.shopping_cart_rounded),
                        ),
                        title: Text(
                          cart.label,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${cart.partnerName} · ${mins < 1 ? 'Recién iniciado' : '$mins min en tienda'}',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$symbol${fmt.format(cart.totalAmount)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colors.primary,
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 18),
                          ],
                        ),
                        onTap: () => context.push('/store/cart/${cart.localUuid}'),
                      ),
                    );
                  },
                );
              },
            ),

            // TAB 2: Pedidos enviados hoy a facturación (con re-apertura del código de barras)
            sentTodayAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (sent) {
                if (sent.isEmpty) {
                  return const Center(
                    child: Text(
                      'Aún no has enviado pedidos a facturación hoy.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
                  itemCount: sent.length,
                  itemBuilder: (_, idx) {
                    final cart = sent[idx];
                    final orderName = cart.odooOrderName ?? 'PEDIDO';
                    final timeStr = DateFormat('HH:mm').format(cart.updatedAt);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green.withOpacity(0.14),
                          foregroundColor: Colors.green.shade700,
                          child: const Icon(Icons.qr_code_2_rounded),
                        ),
                        title: Text(
                          orderName,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${cart.partnerName} · $timeStr',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                        trailing: Text(
                          '$symbol${fmt.format(cart.totalAmount)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () {
                          context.push(
                            '/store/ticket',
                            extra: StoreOrderTicketArgs(
                              orderName: orderName,
                              partnerName: cart.partnerName,
                              customerLabel: cart.label,
                              totalAmount: cart.totalAmount,
                              itemsCount: 0,
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
