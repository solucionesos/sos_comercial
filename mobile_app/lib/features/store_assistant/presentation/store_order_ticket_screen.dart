import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/app_providers.dart';
import '../../receipts/receipt_service.dart';

class StoreOrderTicketArgs {
  final String orderName;
  final String partnerName;
  final String customerLabel;
  final double totalAmount;
  final int itemsCount;
  final String? customerPhone;
  final List<ReceiptLineItem> lines;

  const StoreOrderTicketArgs({
    required this.orderName,
    required this.partnerName,
    required this.customerLabel,
    required this.totalAmount,
    required this.itemsCount,
    this.customerPhone,
    this.lines = const [],
  });
}

/// Pantalla de Pase a Caja con número de pedido gigante + Código de Barras Code128 + QR.
class StoreOrderTicketScreen extends ConsumerWidget {
  final StoreOrderTicketArgs args;

  const StoreOrderTicketScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final symbol = session.user?.currencySymbol ?? '\$';
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pase a Caja / Facturación')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.primary.withOpacity(0.4), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'NÚMERO DE PEDIDO PARA CAJA',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: colors.secondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    args.orderName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: colors.primary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: BarcodeWidget(
                      barcode: Barcode.code128(),
                      data: args.orderName,
                      width: double.infinity,
                      height: 82,
                      drawText: false,
                    ),
                  ),
                  const SizedBox(height: 18),
                  BarcodeWidget(
                    barcode: Barcode.qrCode(),
                    data: args.orderName,
                    width: 148,
                    height: 148,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Presenta este código en Caja para facturar',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  const Divider(height: 28),
                  _infoRow('Cliente', args.partnerName),
                  if (args.customerLabel.isNotEmpty && args.customerLabel != args.partnerName)
                    _infoRow('Referencia', args.customerLabel),
                  _infoRow('Asesor', session.user?.name ?? ''),
                  _infoRow('Artículos', '${args.itemsCount}'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL ESTIMADO',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        '$symbol${fmt.format(args.totalAmount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: () {
                final sb = StringBuffer()
                  ..writeln('*${session.license?.companyName ?? 'SOS Comercial'}*')
                  ..writeln('Pase a Caja — Pedido *${args.orderName}*')
                  ..writeln('Cliente: ${args.partnerName}')
                  ..writeln('Asesor: ${session.user?.name ?? ''}')
                  ..writeln('Artículos: ${args.itemsCount}')
                  ..writeln('*TOTAL: $symbol${fmt.format(args.totalAmount)}*');
                ReceiptService.openWhatsApp(
                  phone: args.customerPhone ?? '',
                  message: sb.toString(),
                );
              },
              icon: const Icon(Icons.share_rounded),
              label: const Text('Compartir Número por WhatsApp'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Listo · Volver a Atenciones'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
