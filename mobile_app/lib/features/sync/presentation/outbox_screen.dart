import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/app_providers.dart';

class OutboxScreen extends ConsumerStatefulWidget {
  const OutboxScreen({super.key});

  @override
  ConsumerState<OutboxScreen> createState() => _OutboxScreenState();
}

class _OutboxScreenState extends ConsumerState<OutboxScreen> {
  bool _running = false;

  Future<void> _sync({bool forceFull = false}) async {
    final session = ref.read(sessionControllerProvider);
    if (session.license == null || session.accessToken == null) return;

    setState(() => _running = true);
    try {
      final res = await ref.read(outboxSyncServiceProvider).syncAll(
            license: session.license!,
            accessToken: session.accessToken!,
            forceFullPull: forceFull,
          );
      if (mounted) {
        final pulledSummary = res.pulledCounts.entries
            .map((e) => '${e.key}: ${e.value}')
            .join(', ');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Enviados: ${res.pushedOk} · Fallidos: ${res.pushedFailed}'
              '${pulledSummary.isNotEmpty ? ' · Descargados ($pulledSummary)' : ''}',
            ),
            backgroundColor: res.pushedFailed > 0 ? Colors.orange : Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(outboxItemsProvider);
    final fmt = DateFormat('yyyy-MM-dd HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cola de Sincronización'),
        actions: [
          IconButton(
            tooltip: 'Descarga completa',
            onPressed: _running ? null : () => _sync(forceFull: true),
            icon: const Icon(Icons.cloud_download_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _running ? null : () => _sync(forceFull: false),
                    icon: _running
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.sync),
                    label: Text(_running ? 'Sincronizando...' : 'Sincronizar Ahora'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error cargando cola: $err')),
              data: (items) {
                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay registros en la cola offline.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final statusColor = item.status == 'synced'
                        ? Colors.green
                        : (item.status == 'error' ? Colors.red : Colors.orange);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: Icon(
                          item.status == 'synced'
                              ? Icons.check_circle
                              : (item.status == 'error' ? Icons.error : Icons.schedule),
                          color: statusColor,
                        ),
                        title: Text(
                          item.summaryTitle.isNotEmpty
                              ? item.summaryTitle
                              : '${item.entityType.toUpperCase()} (${item.clientUuid.substring(0, 8)})',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.entityType} · ${fmt.format(item.createdAt)} · intentos: ${item.attempts}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            if (item.lastError != null && item.lastError!.isNotEmpty)
                              Text(
                                item.lastError!,
                                style: const TextStyle(fontSize: 12, color: Colors.red),
                              ),
                          ],
                        ),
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
