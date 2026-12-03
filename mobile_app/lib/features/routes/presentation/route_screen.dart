import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';

const _dayNames = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

final routeStopsProvider = StreamProvider<List<RouteStop>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.routeStops)
        ..orderBy([
          (t) => OrderingTerm.asc(t.dayOfWeek),
          (t) => OrderingTerm.asc(t.sequence),
        ]))
      .watch();
});

final customersMapProvider = StreamProvider<Map<int, Customer>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.customers).watch().map((list) => {for (final c in list) c.id: c});
});

/// IDs de clientes visitados hoy (desde Outbox local) para calcular Planeado vs. Ejecutado.
final visitedTodayPartnerIdsProvider = StreamProvider<Set<int>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  return (db.select(db.outboxQueue)
        ..where((t) =>
            t.entityType.equals('visit') &
            t.createdAt.isBiggerOrEqualValue(startOfDay)))
      .watch()
      .map((rows) {
    final ids = <int>{};
    for (final row in rows) {
      try {
        final payload = jsonDecode(row.payloadJson) as Map;
        final pid = (payload['partner_id'] as num?)?.toInt();
        if (pid != null) ids.add(pid);
      } catch (_) {}
    }
    return ids;
  });
});

class RouteScreen extends ConsumerStatefulWidget {
  const RouteScreen({super.key});

  @override
  ConsumerState<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends ConsumerState<RouteScreen> {
  // DateTime.weekday: 1=Lunes..7=Domingo -> Odoo: 0=Lunes..6=Domingo
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now().weekday - 1;
  }

  Future<void> _openDirections(Customer customer) async {
    Uri uri;
    if (customer.latitude != 0.0 || customer.longitude != 0.0) {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${customer.latitude},${customer.longitude}',
      );
    } else {
      final query = Uri.encodeComponent(
        [customer.street, customer.city, 'Colombia']
            .where((s) => s.trim().isNotEmpty)
            .join(', '),
      );
      uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    }

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró una app de mapas instalada.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stopsAsync = ref.watch(routeStopsProvider);
    final customersMap = ref.watch(customersMapProvider).valueOrNull ?? const {};
    final visitedToday = ref.watch(visitedTodayPartnerIdsProvider).valueOrNull ?? const {};
    final colors = Theme.of(context).colorScheme;
    final todayIndex = DateTime.now().weekday - 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Ruta Comercial')),
      body: Column(
        children: [
          // Selector de día de la semana
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _dayNames.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final isSelected = idx == _selectedDay;
                final isToday = idx == todayIndex;
                return ChoiceChip(
                  label: Text(isToday ? '${_dayNames[idx]} (Hoy)' : _dayNames[idx]),
                  selected: isSelected,
                  selectedColor: colors.primary.withOpacity(0.2),
                  onSelected: (_) => setState(() => _selectedDay = idx),
                );
              },
            ),
          ),
          Expanded(
            child: stopsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error cargando rutero: $err')),
              data: (allStops) {
                final dayStops = allStops
                    .where((s) => s.dayOfWeek == _selectedDay)
                    .toList();

                if (dayStops.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No tienes clientes programados para ${_dayNames[_selectedDay]}.\n'
                        'Configura tu rutero en Odoo (SOS Comercial → Ruteros Comerciales) y presiona Sincronizar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ),
                  );
                }

                final completedCount = _selectedDay == todayIndex
                    ? dayStops.where((s) => visitedToday.contains(s.partnerId)).length
                    : 0;
                final progress = dayStops.isEmpty ? 0.0 : completedCount / dayStops.length;

                return Column(
                  children: [
                    if (_selectedDay == todayIndex)
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE4DED9)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Avance de Ruta Hoy',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '$completedCount / ${dayStops.length} visitados',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: colors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(99),
                              color: colors.primary,
                              backgroundColor: const Color(0xFFE4DED9),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: dayStops.length,
                        itemBuilder: (_, idx) {
                          final stop = dayStops[idx];
                          final customer = customersMap[stop.partnerId];
                          final isDone = _selectedDay == todayIndex &&
                              visitedToday.contains(stop.partnerId);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor:
                                            isDone ? Colors.green : colors.secondary,
                                        foregroundColor: Colors.white,
                                        child: isDone
                                            ? const Icon(Icons.check, size: 18)
                                            : Text(
                                                '${stop.sequence}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              customer?.name ?? 'Cliente #${stop.partnerId}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            if (customer != null &&
                                                (customer.street.isNotEmpty ||
                                                    customer.city.isNotEmpty))
                                              Text(
                                                [customer.street, customer.city]
                                                    .where((s) => s.isNotEmpty)
                                                    .join(' · '),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (isDone)
                                        const Chip(
                                          label: Text('Visitado', style: TextStyle(fontSize: 11)),
                                          backgroundColor: Color(0xFFD1FAE5),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                    ],
                                  ),
                                  if (stop.notes.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      stop.notes,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                  if (customer != null) ...[
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () => _openDirections(customer),
                                            icon: const Icon(Icons.directions_rounded, size: 18),
                                            label: const Text('Cómo llegar'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size.fromHeight(40),
                                            ),
                                            onPressed: () =>
                                                context.push('/visit-flow', extra: customer),
                                            icon: const Icon(Icons.location_on_rounded, size: 18),
                                            label: const Text('Visitar'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
