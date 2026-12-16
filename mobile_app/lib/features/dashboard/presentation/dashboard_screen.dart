import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/update/app_update_service.dart';

class _AdvisorKpis {
  final double salesMonth;
  final double salesTarget;
  final int ordersMonthCount;
  final double collectionsMonth;
  final double collectionsTarget;
  final int visitsToday;
  final int visitsMonth;
  final double effectivenessPct;

  const _AdvisorKpis({
    required this.salesMonth,
    required this.salesTarget,
    required this.ordersMonthCount,
    required this.collectionsMonth,
    required this.collectionsTarget,
    required this.visitsToday,
    required this.visitsMonth,
    required this.effectivenessPct,
  });

  factory _AdvisorKpis.fromJson(Map<String, dynamic> m) {
    return _AdvisorKpis(
      salesMonth: (m['sales_month'] as num?)?.toDouble() ?? 0.0,
      salesTarget: (m['sales_target'] as num?)?.toDouble() ?? 0.0,
      ordersMonthCount: (m['orders_month_count'] as num?)?.toInt() ?? 0,
      collectionsMonth: (m['collections_month'] as num?)?.toDouble() ?? 0.0,
      collectionsTarget: (m['collections_target'] as num?)?.toDouble() ?? 0.0,
      visitsToday: (m['visits_today'] as num?)?.toInt() ?? 0,
      visitsMonth: (m['visits_month'] as num?)?.toInt() ?? 0,
      effectivenessPct: (m['effectiveness_pct'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _syncing = false;
  bool _loadingKpis = false;
  _AdvisorKpis? _kpis;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _loadKpis();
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

  Future<void> _loadKpis() async {
    final session = ref.read(sessionControllerProvider);
    if (session.license == null || session.accessToken == null) return;
    setState(() => _loadingKpis = true);
    try {
      final resp = await ref.read(apiClientProvider).getOdoo(
            odooBaseUrl: session.license!.odoo.baseUrl,
            database: session.license!.odoo.database,
            accessToken: session.accessToken!,
            path: '/api/v2/sos-comercial/dashboard/kpis',
          );
      if (mounted && resp.data is Map) {
        setState(() {
          _kpis = _AdvisorKpis.fromJson(Map<String, dynamic>.from(resp.data as Map));
        });
      }
    } catch (_) {
      // En modo offline se oculta silenciosamente o conserva los últimos KPIs en memoria
    } finally {
      if (mounted) setState(() => _loadingKpis = false);
    }
  }

  Future<void> _runQuickSync() async {
    final session = ref.read(sessionControllerProvider);
    if (session.license == null || session.accessToken == null) return;

    setState(() => _syncing = true);
    try {
      final result = await ref.read(outboxSyncServiceProvider).syncAll(
            license: session.license!,
            accessToken: session.accessToken!,
          );
      await _loadKpis();
      await ref.read(sessionControllerProvider.notifier).refreshAppPolicy();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Sincronización completa · Enviados: ${result.pushedOk} · Errores: ${result.pushedFailed}',
            ),
            backgroundColor: result.pushedFailed > 0 ? Colors.orange : Colors.green,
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

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final pendingCount = ref.watch(pendingOutboxCountProvider).valueOrNull ?? 0;
    final license = session.license;
    final user = session.user;
    final modules = license?.modules;
    final colors = Theme.of(context).colorScheme;
    final symbol = user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0', 'es_CO');

    return Scaffold(
      appBar: AppBar(
        title: Text(session.activeBranding.appTitle),
        actions: [
          if (modules?.storeAssistant == true &&
              (user?.advisorMode == 'hybrid' || user?.advisorMode == 'store'))
            IconButton(
              tooltip: 'Cambiar a Modo Tienda',
              onPressed: () => context.go('/store'),
              icon: const Icon(Icons.storefront_rounded),
            ),
          IconButton(
            tooltip: 'Buscar actualización',
            onPressed: () {
              AppUpdateService.checkAndPrompt(
                context,
                licenseServerUrl: session.licenseServerUrl,
                fallbackInfo: session.license?.appUpdate,
                manualCheck: true,
              );
            },
            icon: const Icon(Icons.system_update_outlined),
          ),
          IconButton(
            tooltip: 'Cola de sincronización',
            onPressed: () => context.push('/sync'),
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.cloud_sync_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => ref.read(sessionControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadKpis,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            // Tarjeta de bienvenida + estado de licencia
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.secondary, colors.secondary.withOpacity(0.9)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border(bottom: BorderSide(color: colors.primary, width: 3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hola, ${user?.name ?? 'Asesor'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${license?.companyName ?? ''} · ${license?.planName ?? ''}',
                    style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _HeaderPill(label: 'Odoo ${license?.odoo.version ?? ''}'),
                      _HeaderPill(
                        label: pendingCount == 0 ? 'Al día' : '$pendingCount pendientes',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Dashboard de Metas del Asesor
            if (_kpis != null || _loadingKpis) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _kpis == null
                      ? const Row(
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 10),
                            Text('Cargando desempeño del mes...'),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Mi Desempeño del Mes',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.refresh_rounded, size: 18),
                                  onPressed: _loadingKpis ? null : _loadKpis,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _GoalBar(
                              label: 'Ventas (${_kpis!.ordersMonthCount} pedidos)',
                              current: _kpis!.salesMonth,
                              target: _kpis!.salesTarget,
                              symbol: symbol,
                              fmt: fmt,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 12),
                            _GoalBar(
                              label: 'Recaudo de Cartera',
                              current: _kpis!.collectionsMonth,
                              target: _kpis!.collectionsTarget,
                              symbol: symbol,
                              fmt: fmt,
                              color: Colors.teal.shade700,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                _MiniKpi(
                                  label: 'Visitas Hoy',
                                  value: '${_kpis!.visitsToday}',
                                  color: colors.secondary,
                                ),
                                _MiniKpi(
                                  label: 'Visitas Mes',
                                  value: '${_kpis!.visitsMonth}',
                                  color: colors.secondary,
                                ),
                                _MiniKpi(
                                  label: 'Efectividad',
                                  value: '${_kpis!.effectivenessPct.toStringAsFixed(0)}%',
                                  color: Colors.green.shade700,
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            const Text(
              'Módulos Habilitados',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            if (modules?.routes == true)
              _ModuleCard(
                icon: Icons.route_rounded,
                color: Colors.indigo.shade600,
                title: 'Mi Ruta de Hoy',
                subtitle: 'Clientes programados, avance diario y cómo llegar',
                onTap: () => context.push('/routes'),
              ),

            if (modules?.customers == true)
              _ModuleCard(
                icon: Icons.people_alt_rounded,
                color: colors.primary,
                title: 'Clientes y Visitas',
                subtitle: modules?.visitsGps == true
                    ? 'Directorio, cartera y reporte de visitas GPS'
                    : 'Directorio de clientes y ficha comercial',
                onTap: () => context.push('/customers'),
              ),

            if (modules?.catalog == true)
              _ModuleCard(
                icon: Icons.inventory_2_rounded,
                color: colors.secondary,
                title: 'Catálogo de Productos',
                subtitle: modules?.pricelists == true
                    ? 'Precios, tarifas por cliente, escáner e inventario'
                    : 'Precios, escáner de barras e inventario',
                onTap: () => context.push('/catalog'),
              ),

            _ModuleCard(
              icon: Icons.sync_rounded,
              color: Colors.teal.shade700,
              title: 'Sincronización y Cola Offline',
              subtitle: pendingCount == 0
                  ? 'Sin envíos pendientes · Consultar estado'
                  : '$pendingCount registros esperando sincronización',
              onTap: () => context.push('/sync'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _syncing ? null : _runQuickSync,
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        icon: _syncing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
              )
            : const Icon(Icons.sync),
        label: Text(_syncing ? 'Sincronizando...' : 'Sincronizar'),
      ),
    );
  }
}

class _GoalBar extends StatelessWidget {
  final String label;
  final double current;
  final double target;
  final String symbol;
  final NumberFormat fmt;
  final Color color;

  const _GoalBar({
    required this.label,
    required this.current,
    required this.target,
    required this.symbol,
    required this.fmt,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    final pct = target > 0 ? (current / target) * 100.0 : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            Text(
              target > 0
                  ? '$symbol${fmt.format(current)} / $symbol${fmt.format(target)} (${pct.toStringAsFixed(0)}%)'
                  : '$symbol${fmt.format(current)}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        if (target > 0) ...[
          const SizedBox(height: 5),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            borderRadius: BorderRadius.circular(99),
            color: color,
            backgroundColor: const Color(0xFFE4DED9),
          ),
        ],
      ],
    );
  }
}

class _MiniKpi extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniKpi({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F2F0),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  final String label;
  const _HeaderPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withOpacity(0.14),
          child: Icon(icon, color: color, size: 26),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: const TextStyle(fontSize: 13)),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
