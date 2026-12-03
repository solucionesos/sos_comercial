import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/database/app_database.dart';

class ReceiptLineItem {
  final String name;
  final double quantity;
  final double unitPrice;
  final double total;

  const ReceiptLineItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.total,
  });
}

class ReceiptService {
  static String _normalizeColombiaPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.length == 10 && digits.startsWith('3')) {
      return '57$digits';
    }
    return digits;
  }

  /// Abre WhatsApp (costo $0 vía wa.me) con el resumen del pedido o recaudo.
  static Future<void> openWhatsApp({
    required String phone,
    required String message,
  }) async {
    final cleanPhone = _normalizeColombiaPhone(phone);
    final encoded = Uri.encodeComponent(message);
    final uri = cleanPhone.isNotEmpty
        ? Uri.parse('https://wa.me/$cleanPhone?text=$encoded')
        : Uri.parse('https://wa.me/?text=$encoded');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Genera un comprobante PDF de Pedido 100% offline y abre el diálogo nativo para compartir/imprimir.
  static Future<void> shareOrderPdf({
    required String companyName,
    required String advisorName,
    required Customer customer,
    required String referenceCode,
    required List<ReceiptLineItem> lines,
    required double subtotal,
    required double taxes,
    required double total,
    required String currencySymbol,
    String? note,
    Uint8List? signatureBytes,
  }) async {
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final dateStr = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(28),
        build: (ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#51344D'),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      companyName,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'COMPROBANTE DE PEDIDO',
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('#E17726'),
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Ref: ${referenceCode.substring(0, 8).toUpperCase()}',
                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
                    ),
                    pw.Text(
                      dateStr,
                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text('Cliente: ${customer.name}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
          if (customer.vat.isNotEmpty) pw.Text('NIT/Doc: ${customer.vat}', style: const pw.TextStyle(fontSize: 10)),
          if (customer.street.isNotEmpty || customer.city.isNotEmpty)
            pw.Text(
              'Dirección: ${[customer.street, customer.city].where((s) => s.isNotEmpty).join(' · ')}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          pw.Text('Asesor: $advisorName', style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 14),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.white),
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#51344D')),
            cellStyle: const pw.TextStyle(fontSize: 9.5),
            headers: ['Producto', 'Cant.', 'V. Unitario', 'Total'],
            data: lines
                .map((l) => [
                      l.name,
                      fmt.format(l.quantity),
                      '$currencySymbol${fmt.format(l.unitPrice)}',
                      '$currencySymbol${fmt.format(l.total)}',
                    ])
                .toList(),
          ),
          pw.SizedBox(height: 12),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('Subtotal: $currencySymbol${fmt.format(subtotal)}', style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Impuestos: $currencySymbol${fmt.format(taxes)}', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 4),
                pw.Text(
                  'TOTAL: $currencySymbol${fmt.format(total)}',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#E17726'),
                  ),
                ),
              ],
            ),
          ),
          if (note != null && note.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text('Nota: $note', style: const pw.TextStyle(fontSize: 10)),
          ],
          if (signatureBytes != null) ...[
            pw.SizedBox(height: 14),
            pw.Text('Firma del Cliente:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Container(
              height: 64,
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
              child: pw.Image(pw.MemoryImage(signatureBytes), fit: pw.BoxFit.contain),
            ),
          ],
          pw.SizedBox(height: 18),
          pw.Divider(),
          pw.Text(
            'Documento generado desde SOS Comercial (Soluciones Open Source). Sujeto a confirmación de inventario.',
            style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
          ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/pedido_${referenceCode.substring(0, 8)}.pdf');
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Comprobante de pedido para ${customer.name}',
    );
  }

  /// Genera un comprobante PDF de Recaudo 100% offline y abre el diálogo nativo para compartir/imprimir.
  static Future<void> sharePaymentPdf({
    required String companyName,
    required String advisorName,
    required Customer customer,
    required String referenceCode,
    required double amount,
    required String methodName,
    required String paymentRef,
    required String currencySymbol,
    Uint8List? signatureBytes,
  }) async {
    final fmt = NumberFormat('#,##0.##', 'es_CO');
    final dateStr = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(24),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#51344D'),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    companyName,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'RECIBO PROVISIONAL DE RECAUDO',
                    style: pw.TextStyle(
                      color: PdfColor.fromHex('#E17726'),
                      fontSize: 10.5,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 14),
            pw.Text('Fecha: $dateStr', style: const pw.TextStyle(fontSize: 10)),
            pw.Text('Código: ${referenceCode.substring(0, 8).toUpperCase()}', style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 10),
            pw.Text('Recibido de: ${customer.name}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
            if (customer.vat.isNotEmpty) pw.Text('NIT/Doc: ${customer.vat}', style: const pw.TextStyle(fontSize: 10)),
            pw.Text('Asesor: $advisorName', style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 14),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColor.fromHex('#E17726'), width: 1.5),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('MONTO RECAUDADO', style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700)),
                  pw.Text(
                    '$currencySymbol${fmt.format(amount)}',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#51344D'),
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text('Medio de pago: $methodName', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('Referencia: $paymentRef', style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ),
            if (signatureBytes != null) ...[
              pw.SizedBox(height: 14),
              pw.Text('Firma del Cliente:', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Container(
                height: 60,
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
                child: pw.Image(pw.MemoryImage(signatureBytes), fit: pw.BoxFit.contain),
              ),
            ],
            pw.Spacer(),
            pw.Divider(),
            pw.Text(
              'Recibo provisional generado desde SOS Comercial. Sujeto a verificación de tesorería.',
              style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
            ),
          ],
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/recaudo_${referenceCode.substring(0, 8)}.pdf');
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Recibo de recaudo para ${customer.name}',
    );
  }

  /// Diálogo limpio post-guardado con botones WhatsApp + Compartir PDF.
  static Future<void> showShareDialog({
    required BuildContext context,
    required String title,
    required String subtitle,
    required VoidCallback onWhatsApp,
    required Future<void> Function() onSharePdf,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 17))),
          ],
        ),
        content: Text(subtitle),
        actions: [
          TextButton.icon(
            onPressed: () {
              onWhatsApp();
            },
            icon: const Icon(Icons.chat_rounded, color: Colors.green),
            label: const Text('WhatsApp'),
          ),
          TextButton.icon(
            onPressed: () async {
              await onSharePdf();
            },
            icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.deepOrange),
            label: const Text('PDF'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }
}
