import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/barcode_scanner_screen.dart';
import '../domain/pricelist_helper.dart';

final catalogProductsProvider = StreamProvider<List<Product>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.products)
        ..where((t) => t.active.equals(true))
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch();
});

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedCategory = 'Todas';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(catalogProductsProvider);
    final session = ref.watch(sessionControllerProvider);
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de Productos')),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error cargando catálogo: $err')),
        data: (allProducts) {
          if (allProducts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Sin productos locales.\nPresione "Sincronizar" en el inicio para descargar el catálogo.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final categories = <String>{'Todas', ...allProducts.map((p) => p.categoryName)}.toList();
          if (!categories.contains(_selectedCategory)) {
            _selectedCategory = 'Todas';
          }

          final filtered = allProducts.where((p) {
            final matchesCat = _selectedCategory == 'Todas' || p.categoryName == _selectedCategory;
            if (!matchesCat) return false;
            if (_query.isEmpty) return true;
            final q = _query.toLowerCase();
            return p.name.toLowerCase().contains(q) ||
                p.defaultCode.toLowerCase().contains(q) ||
                p.barcode.toLowerCase().contains(q);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre, SKU o código de barras...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_query.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          ),
                        IconButton(
                          tooltip: 'Escanear código de barras',
                          icon: Icon(Icons.qr_code_scanner_rounded, color: colors.primary),
                          onPressed: () async {
                            final code = await Navigator.of(context).push<String>(
                              MaterialPageRoute(
                                builder: (_) => const BarcodeScannerScreen(),
                              ),
                            );
                            if (code != null && code.isNotEmpty && mounted) {
                              _searchCtrl.text = code;
                              setState(() => _query = code);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final cat = categories[idx];
                    final selected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: colors.primary.withOpacity(0.18),
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final prod = filtered[idx];
                    final taxPct = PricelistHelper.totalTaxPercent(prod);
                    final hasStock = prod.qtyAvailable > 0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: _ProductThumb(
                          product: prod,
                          baseUrl: session.license?.odoo.baseUrl ?? '',
                          database: session.license?.odoo.database ?? '',
                          token: session.accessToken ?? '',
                        ),
                        title: Text(
                          prod.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (prod.defaultCode.isNotEmpty || prod.barcode.isNotEmpty)
                                Text(
                                  [
                                    if (prod.defaultCode.isNotEmpty) 'SKU: ${prod.defaultCode}',
                                    if (prod.barcode.isNotEmpty) 'EAN: ${prod.barcode}',
                                  ].join(' · '),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    '$symbol${fmt.format(prod.listPrice)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: colors.primary,
                                    ),
                                  ),
                                  if (taxPct > 0)
                                    Text(
                                      ' +${taxPct.toStringAsFixed(0)}% imp.',
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                    ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: hasStock
                                          ? Colors.green.withOpacity(0.12)
                                          : Colors.red.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      'Stock: ${fmt.format(prod.qtyAvailable)} ${prod.uomName}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: hasStock ? Colors.green.shade800 : Colors.red.shade800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
    );
  }
}

class _ProductThumb extends StatelessWidget {
  final Product product;
  final String baseUrl;
  final String database;
  final String token;

  const _ProductThumb({
    required this.product,
    required this.baseUrl,
    required this.database,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    if (!product.hasImage || product.imageUrl == null || baseUrl.isEmpty || token.isEmpty) {
      return CircleAvatar(
        radius: 24,
        backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
        child: Icon(Icons.inventory_2_outlined, color: Theme.of(context).colorScheme.secondary),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        '$baseUrl${product.imageUrl}?db=$database',
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        headers: {
          'Authorization': 'Bearer $token',
          'X-Odoo-Database': database,
        },
        errorBuilder: (_, __, ___) => CircleAvatar(
          radius: 24,
          backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
          child: Icon(Icons.inventory_2_outlined, color: Theme.of(context).colorScheme.secondary),
        ),
      ),
    );
  }
}
