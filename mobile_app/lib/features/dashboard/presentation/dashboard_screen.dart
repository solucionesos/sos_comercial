import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _syncing = false;

  Future<void> _runQuickSync() async {
    final session = ref.read(sessionControllerProvider);
    if (session.license == null || session.accessToken == null) return;

    setState(() => _syncing = true);
    try {
      final result = await ref.read(outboxSyncServiceProvider).syncAll(
            license: session.license!,
            accessToken: session.accessToken!,
          );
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

    return Scaffold(
      appBar: AppBar(
        title: Text(session.activeBranding.appTitle),
        actions: [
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
      body: ListView(
        padding: const EdgeInsets.all(16),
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
                      label: pendingCount == 0
                          ? 'Al día'
                          : '$pendingCount pendientes',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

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
                  ? 'Precios, tarifas por cliente e inventario'
                  : 'Precios, códigos de barras e inventario',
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
