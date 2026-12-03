import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';

final customersListProvider = StreamProvider<List<Customer>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.customers)
        ..where((t) => t.active.equals(true))
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch();
});

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _onlyOverdue = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCustomerSheet(Customer customer) {
    final session = ref.read(sessionControllerProvider);
    final mods = session.license?.modules;
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  customer.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (customer.vat.isNotEmpty)
                  Text('NIT/Doc: ${customer.vat}', style: TextStyle(color: Colors.grey.shade700)),
                if (customer.street.isNotEmpty || customer.city.isNotEmpty)
                  Text(
                    [customer.street, customer.city].where((s) => s.isNotEmpty).join(' · '),
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                if (customer.phone.isNotEmpty || customer.mobile.isNotEmpty)
                  Text(
                    'Tel: ${customer.mobile.isNotEmpty ? customer.mobile : customer.phone}',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F2F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Cartera Total', style: TextStyle(fontSize: 12)),
                          Text(
                            '$symbol${fmt.format(customer.totalDue)}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Saldo Vencido', style: TextStyle(fontSize: 12)),
                          Text(
                            '$symbol${fmt.format(customer.overdueAmount)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: customer.overdueAmount > 0 ? Colors.red.shade700 : Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (mods?.visitsGps == true)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.push('/visit-flow', extra: customer);
                    },
                    icon: const Icon(Icons.location_on_rounded),
                    label: const Text('Reportar Visita GPS'),
                  ),

                if (mods?.visitsGps != true && mods?.orders == true) ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.push('/orders', extra: customer);
                    },
                    icon: const Icon(Icons.shopping_cart_rounded),
                    label: const Text('Tomar Pedido'),
                  ),
                ],

                if (mods?.orders == true) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: colors.primary,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.push('/customers/orders', extra: customer);
                    },
                    icon: const Icon(Icons.history_rounded),
                    label: const Text('Histórico de Compras / Repetir Pedido'),
                  ),
                ],

                if (mods?.paymentsPortfolio == true) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: colors.secondary,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.push('/payments', extra: customer);
                    },
                    icon: const Icon(Icons.receipt_long_rounded),
                    label: const Text('Ver Cartera / Registrar Recaudo'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersListProvider);
    final session = ref.watch(sessionControllerProvider);
    final canCreate = session.license?.modules.createCustomers == true;
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Clientes')),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/customers/create'),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Nuevo Cliente'),
            )
          : null,
      body: customersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error cargando clientes: $err')),
        data: (allCustomers) {
          if (allCustomers.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Sin clientes locales.\nPresione "Sincronizar" en el inicio para descargar el directorio.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final filtered = allCustomers.where((c) {
            if (_onlyOverdue && c.overdueAmount <= 0) return false;
            if (_query.isEmpty) return true;
            final q = _query.toLowerCase();
            return c.name.toLowerCase().contains(q) ||
                c.vat.toLowerCase().contains(q) ||
                c.city.toLowerCase().contains(q);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      decoration: InputDecoration(
                        hintText: 'Buscar por nombre, NIT o ciudad...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        FilterChip(
                          label: const Text('Solo con mora'),
                          selected: _onlyOverdue,
                          onSelected: (v) => setState(() => _onlyOverdue = v),
                        ),
                        const Spacer(),
                        Text(
                          '${filtered.length} clientes',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final c = filtered[idx];
                    final hasMora = c.overdueAmount > 0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: hasMora
                              ? Colors.red.withOpacity(0.14)
                              : Theme.of(context).colorScheme.primary.withOpacity(0.14),
                          child: Icon(
                            Icons.person,
                            color: hasMora ? Colors.red : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          [
                            if (c.city.isNotEmpty) c.city,
                            if (c.totalDue > 0) 'Saldo: $symbol${fmt.format(c.totalDue)}',
                            if (hasMora) 'Mora: $symbol${fmt.format(c.overdueAmount)}',
                          ].join(' · '),
                          style: TextStyle(
                            fontSize: 12,
                            color: hasMora ? Colors.red.shade700 : Colors.grey.shade700,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _openCustomerSheet(c),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
