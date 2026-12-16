import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/signature_pad_dialog.dart';
import '../../receipts/receipt_service.dart';

final customerInvoicesProvider = StreamProvider.family<List<Invoice>, int>((ref, partnerId) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.invoices)
        ..where((t) => t.partnerId.equals(partnerId))
        ..orderBy([(t) => OrderingTerm.desc(t.daysOverdue)]))
      .watch();
});

final paymentMethodsProvider = StreamProvider<List<PaymentMethod>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.paymentMethods).watch();
});

class PaymentScreen extends ConsumerStatefulWidget {
  final Customer customer;

  const PaymentScreen({super.key, required this.customer});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _picker = ImagePicker();

  int? _selectedJournalId;
  final Set<int> _selectedInvoiceIds = {};
  Uint8List? _proofBytes;
  String? _proofBase64;
  SignatureResult? _signature;
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _captureProof() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1280,
      imageQuality: 75,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _proofBytes = bytes;
      _proofBase64 = base64Encode(bytes);
    });
  }

  Future<void> _savePayment() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '.').trim()) ?? 0.0;
    if (amount <= 0) return;

    final policy = ref.read(sessionControllerProvider).appPolicy;
    if (policy.requirePhotoPayment && _proofBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe adjuntar la foto del comprobante para registrar el recaudo.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (policy.requireSignaturePayment && _signature == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe capturar la firma digital del cliente para registrar el recaudo.'),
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
      final summary = 'Recaudo ${widget.customer.name} · $symbol${fmt.format(amount)}';

      final uuid = await sync.enqueue(
        entityType: 'payment',
        summaryTitle: summary,
        payload: {
          'partner_id': widget.customer.id,
          'journal_id': _selectedJournalId,
          'amount': amount,
          'reference': _refCtrl.text.trim().isEmpty
              ? 'Recaudo SOS Comercial'
              : _refCtrl.text.trim(),
          'invoice_ids': _selectedInvoiceIds.toList(),
          'evidence_base64': _proofBase64,
          'signature_base64': _signature?.base64,
          'created_at_mobile': DateTime.now().toUtc().toIso8601String(),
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
          final methods = ref.read(paymentMethodsProvider).valueOrNull ?? const <PaymentMethod>[];
          final methodName = methods
                  .where((m) => m.id == _selectedJournalId)
                  .map((m) => m.name)
                  .firstOrNull ??
              'Efectivo / Transferencia';
          final payRef = _refCtrl.text.trim().isEmpty
              ? 'Recaudo SOS Comercial'
              : _refCtrl.text.trim();
          final waText = '*${session.license?.companyName ?? 'SOS Comercial'}*\n'
              'Recibo Provisional de Recaudo #${uuid.substring(0, 8).toUpperCase()}\n'
              'Cliente: ${widget.customer.name}\n'
              'Monto recibido: *$symbol${fmt.format(amount)}*\n'
              'Medio: $methodName\n'
              'Ref: $payRef\n'
              'Asesor: ${session.user?.name ?? ''}';

          await ReceiptService.showShareDialog(
            context: context,
            title: 'Recaudo Registrado',
            subtitle: '¿Deseas enviar el recibo provisional al cliente por WhatsApp o compartir el PDF?',
            onWhatsApp: () => ReceiptService.openWhatsApp(
              phone: widget.customer.mobile.isNotEmpty
                  ? widget.customer.mobile
                  : widget.customer.phone,
              message: waText,
            ),
            onSharePdf: () => ReceiptService.sharePaymentPdf(
              companyName: session.license?.companyName ?? 'SOS Comercial',
              advisorName: session.user?.name ?? 'Asesor',
              customer: widget.customer,
              referenceCode: uuid,
              amount: amount,
              methodName: methodName,
              paymentRef: payRef,
              currencySymbol: symbol,
              signatureBytes: _signature?.pngBytes,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Recaudo registrado correctamente.'),
              backgroundColor: Colors.green,
            ),
          );
        }

        if (mounted) {
          context.pop(<String, dynamic>{
            'client_uuid': uuid,
            'summary': summary,
            'amount': amount,
          });
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invoicesAsync = ref.watch(customerInvoicesProvider(widget.customer.id));
    final methodsAsync = ref.watch(paymentMethodsProvider);
    final session = ref.watch(sessionControllerProvider);
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');

    return Scaffold(
      appBar: AppBar(title: const Text('Cartera y Recaudo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.customer.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Cartera total: $symbol${fmt.format(widget.customer.totalDue)}'),
                          Text(
                            'Vencido: $symbol${fmt.format(widget.customer.overdueAmount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: widget.customer.overdueAmount > 0
                                  ? Colors.red.shade700
                                  : Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              const Text('Facturas Pendientes', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              invoicesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (err, _) => Text('Error facturas: $err'),
                data: (invoices) {
                  if (invoices.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          'Sin facturas pendientes registradas localmente.',
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: invoices.map((inv) {
                      final checked = _selectedInvoiceIds.contains(inv.id);
                      final overdue = inv.daysOverdue > 0;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: CheckboxListTile(
                          value: checked,
                          onChanged: (v) {
                            setState(() {
                              if (v == true) {
                                _selectedInvoiceIds.add(inv.id);
                              } else {
                                _selectedInvoiceIds.remove(inv.id);
                              }
                              final sum = invoices
                                  .where((x) => _selectedInvoiceIds.contains(x.id))
                                  .fold(0.0, (s, x) => s + x.amountResidual);
                              if (sum > 0) {
                                _amountCtrl.text = sum.toStringAsFixed(2);
                              }
                            });
                          },
                          title: Text(inv.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            'Vence: ${inv.invoiceDateDue ?? '-'}'
                            '${overdue ? ' · ${inv.daysOverdue} días de mora' : ' · Al día'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: overdue ? Colors.red.shade700 : Colors.green.shade700,
                            ),
                          ),
                          secondary: Text(
                            '$symbol${fmt.format(inv.amountResidual)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 16),

              methodsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (methods) {
                  if (methods.isEmpty) return const SizedBox.shrink();
                  _selectedJournalId ??= methods.first.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DropdownButtonFormField<int>(
                      value: _selectedJournalId,
                      decoration: const InputDecoration(labelText: 'Método / Diario de Pago'),
                      items: methods
                          .map((m) => DropdownMenuItem<int>(value: m.id, child: Text(m.name)))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedJournalId = val),
                    ),
                  );
                },
              ),

              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Monto Recaudado ($symbol) *',
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                validator: (v) {
                  final parsed = double.tryParse((v ?? '').replaceAll(',', '.').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Ingrese un monto válido mayor a cero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _refCtrl,
                decoration: const InputDecoration(
                  labelText: 'Referencia / No. Recibo / Consignación',
                  prefixIcon: Icon(Icons.confirmation_number_outlined),
                ),
              ),
              const SizedBox(height: 14),

              if (_proofBytes != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(_proofBytes!, height: 160, fit: BoxFit.cover),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton.icon(
                onPressed: _captureProof,
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(
                  _proofBytes != null
                      ? 'Cambiar foto comprobante'
                      : (session.appPolicy.requirePhotoPayment
                          ? 'Adjuntar Foto Comprobante (obligatorio) *'
                          : 'Adjuntar Foto Comprobante (opcional)'),
                ),
              ),
              const SizedBox(height: 10),
              if (_signature != null) ...[
                Container(
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Image.memory(_signature!.pngBytes, fit: BoxFit.contain),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                onPressed: () async {
                  final sig = await SignaturePadDialog.show(context, title: 'Firma de Recaudo');
                  if (sig != null && mounted) setState(() => _signature = sig);
                },
                icon: Icon(
                  _signature != null ? Icons.verified_rounded : Icons.draw_rounded,
                  color: _signature != null ? Colors.green : null,
                ),
                label: Text(
                  _signature != null
                      ? 'Cambiar Firma del Cliente'
                      : (session.appPolicy.requireSignaturePayment
                          ? 'Firma Digital del Cliente (obligatorio) *'
                          : 'Firma Digital del Cliente (opcional)'),
                ),
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: _saving ? null : _savePayment,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Registrar Recaudo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
