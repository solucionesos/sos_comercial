import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/location/gps_service.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/barcode_scanner_screen.dart';
import '../../../core/widgets/signature_pad_dialog.dart';
import '../../../core/widgets/voice_mic_button.dart';
import '../../catalog/domain/pricelist_helper.dart';
import '../../catalog/presentation/catalog_screen.dart';
import '../../receipts/receipt_service.dart';

class _CartLine {
  final Product product;
  double quantity;
  double unitPrice;
  double discount = 0.0;

  _CartLine({
    required this.product,
    required this.quantity,
    required this.unitPrice,
  });

  double get subtotal => quantity * unitPrice * (1.0 - (discount / 100.0));
  double get taxAmount => subtotal * (PricelistHelper.totalTaxPercent(product) / 100.0);
  double get total => subtotal + taxAmount;
}

class OrderScreenArgs {
  final Customer customer;
  final List<Map<String, dynamic>> prefillLines;

  const OrderScreenArgs({
    required this.customer,
    this.prefillLines = const [],
  });
}

class OrderScreen extends ConsumerStatefulWidget {
  final Customer customer;
  final List<Map<String, dynamic>> prefillLines;

  const OrderScreen({
    super.key,
    required this.customer,
    this.prefillLines = const [],
  });

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  final List<_CartLine> _lines = [];
  final _noteCtrl = TextEditingController();
  final _picker = ImagePicker();
  Pricelist? _customerPricelist;
  SignatureResult? _signature;
  String? _photoBase64;
  double? _lat;
  double? _lon;
  bool _locating = false;
  bool _saving = false;

  Future<void> _captureGps() async {
    setState(() => _locating = true);
    try {
      final pos = await GpsService.captureCurrentPosition();
      if (mounted) {
        setState(() {
          _lat = pos.latitude;
          _lon = pos.longitude;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _capturePhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1280,
      imageQuality: 75,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) {
      setState(() => _photoBase64 = base64Encode(bytes));
    }
  }

  @override
  void initState() {
    super.initState();
    _initPricelistAndPrefill();
  }

  Future<void> _initPricelistAndPrefill() async {
    final db = ref.read(appDatabaseProvider);
    Pricelist? pl;
    final pid = widget.customer.pricelistId;
    if (pid != null) {
      pl = await (db.select(db.pricelists)..where((t) => t.id.equals(pid)))
          .getSingleOrNull();
    }

    final prefilled = <_CartLine>[];
    if (widget.prefillLines.isNotEmpty) {
      final usePricelists =
          ref.read(sessionControllerProvider).license?.modules.pricelists == true;
      final allProds = await db.select(db.products).get();
      final prodMap = {for (final p in allProds) p.id: p};

      for (final item in widget.prefillLines) {
        final prodId = (item['product_id'] as num?)?.toInt();
        final qty = (item['quantity'] as num?)?.toDouble() ?? 1.0;
        if (prodId == null || qty <= 0) continue;
        final prod = prodMap[prodId];
        if (prod == null) continue;

        final unitPrice = usePricelists
            ? PricelistHelper.computeUnitPrice(
                product: prod,
                quantity: qty,
                pricelist: pl,
              )
            : prod.listPrice;
        prefilled.add(_CartLine(product: prod, quantity: qty, unitPrice: unitPrice));
      }
    }

    if (mounted) {
      setState(() {
        _customerPricelist = pl;
        if (prefilled.isNotEmpty) {
          _lines
            ..clear()
            ..addAll(prefilled);
        }
      });
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  double get _subtotal => _lines.fold(0.0, (s, l) => s + l.subtotal);
  double get _taxes => _lines.fold(0.0, (s, l) => s + l.taxAmount);
  double get _grandTotal => _subtotal + _taxes;

  void _openProductPicker(List<Product> products) {
    String query = '';
    final usePricelists =
        ref.read(sessionControllerProvider).license?.modules.pricelists == true;
    final symbol = ref.read(sessionControllerProvider).user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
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
              builder: (_, scrollCtrl) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: TextField(
                        autofocus: true,
                        onChanged: (v) => setSheetState(() => query = v.trim()),
                        decoration: const InputDecoration(
                          hintText: 'Buscar producto para agregar...',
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
                              '$symbol${fmt.format(price)} · Stock: ${fmt.format(prod.qtyAvailable)}',
                            ),
                            trailing: const Icon(Icons.add_circle_outline),
                            onTap: () {
                              Navigator.pop(ctx);
                              _addProduct(prod);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _addProduct(Product prod) {
    final usePricelists =
        ref.read(sessionControllerProvider).license?.modules.pricelists == true;
    setState(() {
      final existingIdx = _lines.indexWhere((l) => l.product.id == prod.id);
      if (existingIdx >= 0) {
        final line = _lines[existingIdx];
        line.quantity += 1;
        if (usePricelists) {
          line.unitPrice = PricelistHelper.computeUnitPrice(
            product: prod,
            quantity: line.quantity,
            pricelist: _customerPricelist,
          );
        }
      } else {
        final price = usePricelists
            ? PricelistHelper.computeUnitPrice(
                product: prod,
                quantity: 1,
                pricelist: _customerPricelist,
              )
            : prod.listPrice;
        _lines.add(_CartLine(product: prod, quantity: 1, unitPrice: price));
      }
    });
  }

  Future<void> _scanAndAdd(List<Product> products) async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (code == null || code.isEmpty || !mounted) return;
    final norm = code.trim().toLowerCase();
    final match = products.where(
      (p) => p.barcode.toLowerCase() == norm || p.defaultCode.toLowerCase() == norm,
    );
    if (match.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Producto no encontrado para código "$code"'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    final prod = match.first;
    _addProduct(prod);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Agregado: ${prod.name}'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveOrder() async {
    if (_lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agregue al menos un producto al pedido.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final policy = ref.read(sessionControllerProvider).appPolicy;
    if (policy.requireGpsOrder && (_lat == null || _lon == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe capturar la ubicación GPS antes de confirmar el pedido.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (policy.requirePhotoOrder && _photoBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe tomar una foto de evidencia antes de confirmar el pedido.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (policy.requireSignatureOrder && _signature == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe capturar la firma digital del cliente antes de confirmar el pedido.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final symbol = ref.read(sessionControllerProvider).user?.currencySymbol ?? '\$';
      final fmt = NumberFormat('#,##0.##', 'es_CO');
      final sync = ref.read(outboxSyncServiceProvider);
      final summary = 'Pedido ${widget.customer.name} · $symbol${fmt.format(_grandTotal)}';

      final uuid = await sync.enqueue(
        entityType: 'order',
        summaryTitle: summary,
        payload: {
          'partner_id': widget.customer.id,
          'pricelist_id': _customerPricelist?.id ?? widget.customer.pricelistId,
          'note': _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
          'signature_base64': _signature?.base64,
          'evidence_base64': _photoBase64,
          if (_lat != null) 'latitude': _lat,
          if (_lon != null) 'longitude': _lon,
          'created_at_mobile': DateTime.now().toUtc().toIso8601String(),
          'lines': _lines
              .map((l) => {
                    'product_id': l.product.id,
                    'quantity': l.quantity,
                    'price_unit': l.unitPrice,
                    'discount': l.discount,
                  })
              .toList(),
        },
      );

      final session = ref.read(sessionControllerProvider);
      if (session.license != null && session.accessToken != null) {
        await sync
            .pushOutbox(license: session.license!, accessToken: session.accessToken!)
            .catchError((_) => (ok: 0, failed: 0));
      }

      if (mounted) {
        final allowReceipts = session.license?.modules.whatsappReceipts == true;
        if (allowReceipts) {
          final receiptLines = _lines
              .map((l) => ReceiptLineItem(
                    name: l.product.name,
                    quantity: l.quantity,
                    unitPrice: l.unitPrice,
                    total: l.total,
                  ))
              .toList();
          final waText = StringBuffer()
            ..writeln('*${session.license?.companyName ?? 'SOS Comercial'}*')
            ..writeln('Comprobante de Pedido #${uuid.substring(0, 8).toUpperCase()}')
            ..writeln('Cliente: ${widget.customer.name}')
            ..writeln('---');
          for (final l in receiptLines) {
            waText.writeln('• ${l.name} x${fmt.format(l.quantity)}: $symbol${fmt.format(l.total)}');
          }
          waText
            ..writeln('---')
            ..writeln('*TOTAL: $symbol${fmt.format(_grandTotal)}*');
          if (_noteCtrl.text.trim().isNotEmpty) {
            waText.writeln('Nota: ${_noteCtrl.text.trim()}');
          }

          await ReceiptService.showShareDialog(
            context: context,
            title: 'Pedido Guardado',
            subtitle: '¿Deseas enviar el comprobante al cliente por WhatsApp o compartir el PDF?',
            onWhatsApp: () => ReceiptService.openWhatsApp(
              phone: widget.customer.mobile.isNotEmpty
                  ? widget.customer.mobile
                  : widget.customer.phone,
              message: waText.toString(),
            ),
            onSharePdf: () => ReceiptService.shareOrderPdf(
              companyName: session.license?.companyName ?? 'SOS Comercial',
              advisorName: session.user?.name ?? 'Asesor',
              customer: widget.customer,
              referenceCode: uuid,
              lines: receiptLines,
              subtotal: _subtotal,
              taxes: _taxes,
              total: _grandTotal,
              currencySymbol: symbol,
              note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
              signatureBytes: _signature?.pngBytes,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pedido guardado correctamente.'),
              backgroundColor: Colors.green,
            ),
          );
        }

        if (mounted) {
          context.pop(<String, dynamic>{
            'client_uuid': uuid,
            'summary': summary,
            'total': _grandTotal,
          });
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(catalogProductsProvider);
    final session = ref.watch(sessionControllerProvider);
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final colors = Theme.of(context).colorScheme;

    final creditLimit = widget.customer.creditLimit;
    final projectedDebt = widget.customer.totalDue + _grandTotal;
    final exceedsCredit = creditLimit > 0 && projectedDebt > creditLimit;

    return Scaffold(
      appBar: AppBar(title: const Text('Toma de Pedido')),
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
                if (_customerPricelist != null)
                  Text(
                    'Tarifa aplicada: ${_customerPricelist!.name}',
                    style: TextStyle(fontSize: 12, color: colors.secondary),
                  ),
                if (exceedsCredit)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '⚠️ Advertencia: Este pedido excede el cupo de crédito ($symbol${fmt.format(creditLimit)}).',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: productsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (err, _) => Text('Error catálogo: $err'),
              data: (products) => Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                      onPressed: products.isEmpty ? null : () => _openProductPicker(products),
                      icon: const Icon(Icons.add_shopping_cart_rounded),
                      label: const Text('Agregar Producto'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: products.isEmpty ? null : () => _scanAndAdd(products),
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                      label: const Text('Escanear'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _lines.isEmpty
                ? const Center(
                    child: Text(
                      'El carrito está vacío.\nAgregue productos para armar el pedido.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _lines.length,
                    itemBuilder: (_, idx) {
                      final line = _lines[idx];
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
                                      line.product.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$symbol${fmt.format(line.unitPrice)} x ${fmt.format(line.quantity)} = $symbol${fmt.format(line.total)}',
                                      style: TextStyle(fontSize: 13, color: colors.primary),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () {
                                  setState(() {
                                    if (line.quantity > 1) {
                                      line.quantity -= 1;
                                    } else {
                                      _lines.removeAt(idx);
                                    }
                                  });
                                },
                              ),
                              Text(
                                fmt.format(line.quantity),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => setState(() => line.quantity += 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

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
                      labelText: 'Nota de entrega (opcional)',
                      isDense: true,
                      suffixIcon: VoiceMicButton(
                        controller: _noteCtrl,
                        tooltip: 'Dictar nota',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _locating ? null : _captureGps,
                        icon: _locating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(
                                _lat != null ? Icons.location_on_rounded : Icons.my_location_rounded,
                                size: 18,
                                color: _lat != null ? Colors.green : null,
                              ),
                        label: Text(
                          _lat != null
                              ? 'GPS OK'
                              : (session.appPolicy.requireGpsOrder ? 'GPS *' : 'GPS'),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _capturePhoto,
                        icon: Icon(
                          _photoBase64 != null ? Icons.check_circle_outline : Icons.camera_alt_outlined,
                          size: 18,
                          color: _photoBase64 != null ? Colors.green : null,
                        ),
                        label: Text(
                          _photoBase64 != null
                              ? 'Foto OK'
                              : (session.appPolicy.requirePhotoOrder ? 'Foto *' : 'Foto'),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final sig = await SignaturePadDialog.show(context);
                          if (sig != null && mounted) setState(() => _signature = sig);
                        },
                        icon: Icon(
                          _signature != null ? Icons.verified_rounded : Icons.draw_rounded,
                          size: 18,
                          color: _signature != null ? Colors.green : null,
                        ),
                        label: Text(
                          _signature != null
                              ? 'Firmado'
                              : (session.appPolicy.requireSignatureOrder ? 'Firmar *' : 'Firmar'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Subtotal: $symbol${fmt.format(_subtotal)}'),
                      Text('Impuestos: $symbol${fmt.format(_taxes)}'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TOTAL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(
                        '$symbol${fmt.format(_grandTotal)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _saving ? null : _saveOrder,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Confirmar Pedido'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
