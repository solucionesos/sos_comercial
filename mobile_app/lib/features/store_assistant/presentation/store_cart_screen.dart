import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/voice_mic_button.dart';
import '../../catalog/domain/pricelist_helper.dart';
import '../../catalog/presentation/catalog_screen.dart';
import '../../customers/presentation/customers_screen.dart';
import 'continuous_barcode_scanner_screen.dart';
import 'store_order_ticket_screen.dart';

final storeCartLinesProvider =
    StreamProvider.family<List<StoreCartLine>, String>((ref, cartUuid) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.storeCartLines)
        ..where((t) => t.cartUuid.equals(cartUuid))
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
      .watch();
});

class StoreCartScreen extends ConsumerStatefulWidget {
  final String cartUuid;

  const StoreCartScreen({super.key, required this.cartUuid});

  @override
  ConsumerState<StoreCartScreen> createState() => _StoreCartScreenState();
}

class _StoreCartScreenState extends ConsumerState<StoreCartScreen> {
  StoreCart? _cart;
  Pricelist? _customerPricelist;
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCart() async {
    final db = ref.read(appDatabaseProvider);
    final cart = await (db.select(db.storeCarts)
          ..where((t) => t.localUuid.equals(widget.cartUuid)))
        .getSingleOrNull();
    if (cart == null) return;
    _noteCtrl.text = cart.note;
    Pricelist? pl;
    if (cart.partnerId != null) {
      final cust = await (db.select(db.customers)
            ..where((t) => t.id.equals(cart.partnerId!)))
          .getSingleOrNull();
      if (cust?.pricelistId != null) {
        pl = await (db.select(db.pricelists)
              ..where((t) => t.id.equals(cust!.pricelistId!)))
            .getSingleOrNull();
      }
    }
    if (mounted) {
      setState(() {
        _cart = cart;
        _customerPricelist = pl;
      });
    }
  }

  Future<void> _recalcAndSaveTotal() async {
    final db = ref.read(appDatabaseProvider);
    final lines = await (db.select(db.storeCartLines)
          ..where((t) => t.cartUuid.equals(widget.cartUuid)))
        .get();
    double total = 0.0;
    for (final l in lines) {
      final sub = l.quantity * l.unitPrice * (1.0 - (l.discount / 100.0));
      total += sub + (sub * (l.taxPercent / 100.0));
    }
    await (db.update(db.storeCarts)
          ..where((t) => t.localUuid.equals(widget.cartUuid)))
        .write(StoreCartsCompanion(
      totalAmount: Value(total),
      note: Value(_noteCtrl.text.trim()),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> _addProduct(Product prod) async {
    final db = ref.read(appDatabaseProvider);
    final usePricelists =
        ref.read(sessionControllerProvider).license?.modules.pricelists == true;

    final existing = await (db.select(db.storeCartLines)
          ..where((t) =>
              t.cartUuid.equals(widget.cartUuid) &
              t.productId.equals(prod.id)))
        .getSingleOrNull();

    if (existing != null) {
      final newQty = existing.quantity + 1.0;
      final newPrice = usePricelists
          ? PricelistHelper.computeUnitPrice(
              product: prod,
              quantity: newQty,
              pricelist: _customerPricelist,
            )
          : prod.listPrice;
      await (db.update(db.storeCartLines)
            ..where((t) => t.id.equals(existing.id)))
          .write(StoreCartLinesCompanion(
        quantity: Value(newQty),
        unitPrice: Value(newPrice),
      ));
    } else {
      final price = usePricelists
          ? PricelistHelper.computeUnitPrice(
              product: prod,
              quantity: 1.0,
              pricelist: _customerPricelist,
            )
          : prod.listPrice;
      await db.into(db.storeCartLines).insert(StoreCartLinesCompanion.insert(
            cartUuid: widget.cartUuid,
            productId: prod.id,
            productName: prod.name,
            defaultCode: Value(prod.defaultCode),
            barcode: Value(prod.barcode),
            quantity: const Value(1.0),
            unitPrice: Value(price),
            taxPercent: Value(PricelistHelper.totalTaxPercent(prod)),
          ));
    }
    await _recalcAndSaveTotal();
  }

  Future<void> _updateLineQty(StoreCartLine line, double delta) async {
    final db = ref.read(appDatabaseProvider);
    final nextQty = line.quantity + delta;
    if (nextQty <= 0) {
      await (db.delete(db.storeCartLines)..where((t) => t.id.equals(line.id)))
          .go();
    } else {
      await (db.update(db.storeCartLines)..where((t) => t.id.equals(line.id)))
          .write(StoreCartLinesCompanion(quantity: Value(nextQty)));
    }
    await _recalcAndSaveTotal();
  }

  Future<void> _editLineDiscount(StoreCartLine line, double maxDisc) async {
    final ctrl = TextEditingController(text: line.discount.toStringAsFixed(1));
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Descuento (%)'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Porcentaje (máx. ${maxDisc.toStringAsFixed(1)}%)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.replaceAll(',', '.').trim()) ?? 0.0;
              Navigator.pop(ctx, v.clamp(0.0, maxDisc));
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
    if (result == null) return;
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.storeCartLines)..where((t) => t.id.equals(line.id)))
        .write(StoreCartLinesCompanion(discount: Value(result)));
    await _recalcAndSaveTotal();
  }

  Future<void> _openContinuousScanner(List<Product> products, int currentCount) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContinuousBarcodeScannerScreen(
          initialItemsCount: currentCount,
          onBarcodeScanned: (code) async {
            final norm = code.trim().toLowerCase();
            final match = products.where(
              (p) =>
                  p.barcode.toLowerCase() == norm ||
                  p.defaultCode.toLowerCase() == norm,
            );
            if (match.isEmpty) return null;
            final prod = match.first;
            await _addProduct(prod);
            return prod.name;
          },
        ),
      ),
    );
  }

  Future<void> _showOtherWarehousesStock(Product prod) async {
    final session = ref.read(sessionControllerProvider);
    if (session.license == null || session.accessToken == null) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => FutureBuilder(
        future: ref.read(apiClientProvider).getOdoo(
              odooBaseUrl: session.license!.odoo.baseUrl,
              database: session.license!.odoo.database,
              accessToken: session.accessToken!,
              path: '/api/v2/sos-comercial/catalog/${prod.id}/stock-by-warehouse',
            ),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const AlertDialog(
              content: SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          }
          if (snap.hasError || !snap.hasData) {
            return AlertDialog(
              title: const Text('Stock en otras sedes'),
              content: const Text('No se pudo consultar disponibilidad en otras sedes.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
              ],
            );
          }
          final data = Map<String, dynamic>.from(snap.data!.data as Map);
          final list = (data['warehouses'] as List? ?? [])
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          final fmt = NumberFormat('#,##0.##', 'es_CO');
          return AlertDialog(
            title: Text(prod.name, style: const TextStyle(fontSize: 15)),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final w = list[i];
                  final qty = (w['qty_available'] as num?)?.toDouble() ?? 0.0;
                  return ListTile(
                    dense: true,
                    title: Text((w['warehouse_name'] ?? '').toString()),
                    trailing: Text(
                      fmt.format(qty),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: qty > 0 ? Colors.green.shade700 : Colors.red.shade700,
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
            ],
          );
        },
      ),
    );
  }

  void _openProductPicker(List<Product> products) {
    String query = '';
    final session = ref.read(sessionControllerProvider);
    final usePricelists = session.license?.modules.pricelists == true;
    final showOtherWh = session.appPolicy.store.showOtherWarehouses;
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = products.where((p) {
            if (query.isEmpty) return true;
            final q = query.toLowerCase();
            return p.name.toLowerCase().contains(q) ||
                p.defaultCode.toLowerCase().contains(q) ||
                p.barcode.toLowerCase().contains(q);
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            maxChildSize: 0.95,
            builder: (_, scrollCtrl) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: TextField(
                    autofocus: true,
                    onChanged: (v) => setSheetState(() => query = v.trim()),
                    decoration: const InputDecoration(
                      hintText: 'Buscar por nombre, referencia o código...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    itemCount: filtered.length,
                    itemBuilder: (_, idx) {
                      final prod = filtered[idx];
                      final price = usePricelists
                          ? PricelistHelper.computeUnitPrice(
                              product: prod,
                              quantity: 1,
                              pricelist: _customerPricelist,
                            )
                          : prod.listPrice;
                      return ListTile(
                        title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '$symbol${fmt.format(price)} · Stock tienda: ${fmt.format(prod.qtyAvailable)}',
                          style: TextStyle(
                            color: prod.qtyAvailable > 0 ? Colors.grey.shade700 : Colors.red.shade700,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (showOtherWh)
                              IconButton(
                                tooltip: 'Ver en otras sedes',
                                icon: const Icon(Icons.store_mall_directory_outlined, size: 20),
                                onPressed: () => _showOtherWarehousesStock(prod),
                              ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () {
                                _addProduct(prod);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Agregado: ${prod.name}'),
                                    duration: const Duration(seconds: 1),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          _addProduct(prod);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _editLabel() async {
    final ctrl = TextEditingController(text: _cart?.label ?? '');
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Etiqueta de Atención'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Ej: Señora chaqueta roja, Familia Gómez...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (res == null || res.isEmpty) return;
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.storeCarts)..where((t) => t.localUuid.equals(widget.cartUuid)))
        .write(StoreCartsCompanion(label: Value(res), updatedAt: Value(DateTime.now())));
    await _loadCart();
  }

  Future<void> _pickCustomer() async {
    final customers = ref.read(customersListProvider).valueOrNull ?? const <Customer>[];
    String query = '';
    final canCreate = ref.read(sessionControllerProvider).license?.modules.createCustomers == true;

    final selected = await showModalBottomSheet<Customer>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = customers.where((c) {
            if (query.isEmpty) return true;
            final q = query.toLowerCase();
            return c.name.toLowerCase().contains(q) || c.vat.toLowerCase().contains(q);
          }).toList();
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.8,
            builder: (_, scrollCtrl) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          autofocus: true,
                          onChanged: (v) => setSheetState(() => query = v.trim()),
                          decoration: const InputDecoration(
                            hintText: 'Buscar cliente por nombre o NIT...',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                      ),
                      if (canCreate) ...[
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: 'Crear nuevo cliente',
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.push('/customers/create');
                          },
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    itemCount: filtered.length,
                    itemBuilder: (_, idx) {
                      final c = filtered[idx];
                      return ListTile(
                        title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(c.vat.isNotEmpty ? 'NIT/CC: ${c.vat}' : c.city),
                        onTap: () => Navigator.pop(ctx, c),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (selected == null) return;
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.storeCarts)..where((t) => t.localUuid.equals(widget.cartUuid)))
        .write(StoreCartsCompanion(
      partnerId: Value(selected.id),
      partnerName: Value(selected.name),
      updatedAt: Value(DateTime.now()),
    ));
    await _loadCart();
  }

  Future<void> _sendToCashier(List<StoreCartLine> lines) async {
    if (lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agrega al menos un producto antes de enviar a facturación.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final session = ref.read(sessionControllerProvider);
    if (session.license == null || session.accessToken == null) return;

    setState(() => _submitting = true);
    try {
      await _recalcAndSaveTotal();
      final cart = _cart;
      final partnerId = cart?.partnerId ?? session.appPolicy.store.defaultPartnerId;
      final partnerName = cart?.partnerName ?? session.appPolicy.store.defaultPartnerName;
      final payload = {
        'client_uuid': widget.cartUuid,
        'state': 'sent_to_cashier',
        'started_at': (cart?.startedAt ?? DateTime.now()).toUtc().toIso8601String(),
        'ended_at': DateTime.now().toUtc().toIso8601String(),
        if (partnerId != null) 'partner_id': partnerId,
        'customer_label': cart?.label ?? '',
        if (_customerPricelist != null) 'pricelist_id': _customerPricelist!.id,
        'note': _noteCtrl.text.trim(),
        'lines': lines
            .map((l) => {
                  'product_id': l.productId,
                  'quantity': l.quantity,
                  'price_unit': l.unitPrice,
                  'discount': l.discount,
                })
            .toList(),
      };

      final resp = await ref.read(apiClientProvider).postOdoo(
            odooBaseUrl: session.license!.odoo.baseUrl,
            database: session.license!.odoo.database,
            accessToken: session.accessToken!,
            path: '/api/v2/sos-comercial/store/sessions',
            data: payload,
          );

      final data = Map<String, dynamic>.from(resp.data as Map);
      final orderName = (data['order_name'] ?? 'PEDIDO').toString();
      final orderId = (data['order_id'] as num?)?.toInt();
      final amountTotal = (data['amount_total'] as num?)?.toDouble() ?? _calcTotal(lines);

      final db = ref.read(appDatabaseProvider);
      await (db.update(db.storeCarts)..where((t) => t.localUuid.equals(widget.cartUuid)))
          .write(StoreCartsCompanion(
        status: const Value('sent'),
        odooOrderName: Value(orderName),
        odooOrderId: Value(orderId),
        totalAmount: Value(amountTotal),
        updatedAt: Value(DateTime.now()),
      ));

      if (mounted) {
        final totalItems = lines.fold<int>(0, (s, l) => s + l.quantity.ceil());
        context.pushReplacement(
          '/store/ticket',
          extra: StoreOrderTicketArgs(
            orderName: orderName,
            partnerName: partnerName,
            customerLabel: cart?.label ?? '',
            totalAmount: amountTotal,
            itemsCount: totalItems,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo enviar a facturación: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _abandonCart() async {
    String selectedReason = 'just_looking';
    const reasons = {
      'price': 'Precio',
      'no_stock': 'Sin stock / talla',
      'just_looking': 'Solo mirando',
      'other': 'Otro motivo',
    };

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: const Text('Cerrar sin compra'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Selecciona el motivo (opcional):', style: TextStyle(fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: reasons.entries
                    .map((e) => ChoiceChip(
                          label: Text(e.value),
                          selected: selectedReason == e.key,
                          onSelected: (_) => setDState(() => selectedReason = e.key),
                        ))
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Volver')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Cerrar Atención'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;
    final session = ref.read(sessionControllerProvider);
    final cart = _cart;

    if (session.license != null && session.accessToken != null) {
      try {
        await ref.read(apiClientProvider).postOdoo(
              odooBaseUrl: session.license!.odoo.baseUrl,
              database: session.license!.odoo.database,
              accessToken: session.accessToken!,
              path: '/api/v2/sos-comercial/store/sessions',
              data: {
                'client_uuid': widget.cartUuid,
                'state': 'abandoned',
                'started_at': (cart?.startedAt ?? DateTime.now()).toUtc().toIso8601String(),
                'ended_at': DateTime.now().toUtc().toIso8601String(),
                if (cart?.partnerId != null) 'partner_id': cart!.partnerId,
                'customer_label': cart?.label ?? '',
                'abandon_reason': selectedReason,
                'note': _noteCtrl.text.trim(),
              },
            );
      } catch (_) {}
    }

    final db = ref.read(appDatabaseProvider);
    await (db.update(db.storeCarts)..where((t) => t.localUuid.equals(widget.cartUuid)))
        .write(StoreCartsCompanion(
      status: const Value('abandoned'),
      updatedAt: Value(DateTime.now()),
    ));

    if (mounted) context.pop();
  }

  double _calcTotal(List<StoreCartLine> lines) {
    double total = 0.0;
    for (final l in lines) {
      final sub = l.quantity * l.unitPrice * (1.0 - (l.discount / 100.0));
      total += sub + (sub * (l.taxPercent / 100.0));
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final linesAsync = ref.watch(storeCartLinesProvider(widget.cartUuid));
    final productsAsync = ref.watch(catalogProductsProvider);
    final session = ref.watch(sessionControllerProvider);
    final storePolicy = session.appPolicy.store;
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_cart?.label ?? 'Atención en Tienda'),
        actions: [
          IconButton(
            tooltip: 'Editar etiqueta',
            icon: const Icon(Icons.edit_outlined),
            onPressed: _editLabel,
          ),
          IconButton(
            tooltip: 'Cerrar sin compra',
            icon: const Icon(Icons.cancel_outlined),
            onPressed: _submitting ? null : _abandonCart,
          ),
        ],
      ),
      body: linesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error carrito: $err')),
        data: (lines) {
          final total = _calcTotal(lines);
          final itemsCount = lines.fold<int>(0, (s, l) => s + l.quantity.ceil());

          return Column(
            children: [
              // Cliente actual (Consumidor Final por defecto, editable en 1 toque)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                color: colors.secondary.withOpacity(0.08),
                child: Row(
                  children: [
                    Icon(Icons.person_outline_rounded, color: colors.secondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _cart?.partnerName ?? storePolicy.defaultPartnerName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            'Toca "Cambiar" si requiere factura a nombre propio',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _pickCustomer,
                      child: const Text('Cambiar'),
                    ),
                  ],
                ),
              ),

              // Acciones rápidas: Escáner Continuo + Buscador
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: productsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (err, _) => Text('Error catálogo: $err'),
                  data: (products) => Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: products.isEmpty
                              ? null
                              : () => _openContinuousScanner(products, itemsCount),
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          label: const Text('Escanear Continuo'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: products.isEmpty
                              ? null
                              : () => _openProductPicker(products),
                          icon: const Icon(Icons.search_rounded),
                          label: const Text('Buscar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Lista de líneas del carrito
              Expanded(
                child: lines.isEmpty
                    ? const Center(
                        child: Text(
                          'Acompaña al cliente y escanea los productos\nque vaya eligiendo en la tienda.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: lines.length,
                        itemBuilder: (_, idx) {
                          final line = lines[idx];
                          final sub = line.quantity *
                              line.unitPrice *
                              (1.0 - (line.discount / 100.0));
                          final lineTotal = sub + (sub * (line.taxPercent / 100.0));
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          line.productName,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$symbol${fmt.format(line.unitPrice)} x ${fmt.format(line.quantity)}'
                                          '${line.discount > 0 ? ' (-${line.discount.toStringAsFixed(0)}%)' : ''}'
                                          ' = $symbol${fmt.format(lineTotal)}',
                                          style: TextStyle(fontSize: 13, color: colors.primary),
                                        ),
                                        if (storePolicy.allowDiscount)
                                          TextButton.icon(
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: const Size(0, 28),
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            onPressed: () => _editLineDiscount(
                                              line,
                                              storePolicy.maxDiscountPct,
                                            ),
                                            icon: const Icon(Icons.percent, size: 14),
                                            label: Text(
                                              line.discount > 0
                                                  ? 'Dto: ${line.discount.toStringAsFixed(1)}%'
                                                  : 'Aplicar descuento',
                                              style: const TextStyle(fontSize: 12),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () => _updateLineQty(line, -1),
                                  ),
                                  Text(
                                    fmt.format(line.quantity),
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () => _updateLineQty(line, 1),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Footer de cierre y envío a caja
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE4DED9))),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _noteCtrl,
                        decoration: InputDecoration(
                          labelText: 'Nota para caja / empaque (opcional)',
                          isDense: true,
                          suffixIcon: VoiceMicButton(
                            controller: _noteCtrl,
                            tooltip: 'Dictar nota',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'TOTAL ($itemsCount ítems)',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '$symbol${fmt.format(total)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          backgroundColor: Colors.green.shade700,
                        ),
                        onPressed: _submitting ? null : () => _sendToCashier(lines),
                        icon: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.point_of_sale_rounded),
                        label: const Text('Enviar a Facturación (Generar Número)'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
