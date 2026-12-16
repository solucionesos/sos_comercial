import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Escáner continuo de código de barras para Asesor en Tienda.
/// Escanea un producto, invoca [onBarcodeScanned] para sumarlo al carrito
/// y mantiene la cámara abierta para seguir escaneando sin interrupciones.
class ContinuousBarcodeScannerScreen extends StatefulWidget {
  final Future<String?> Function(String code) onBarcodeScanned;
  final int initialItemsCount;

  const ContinuousBarcodeScannerScreen({
    super.key,
    required this.onBarcodeScanned,
    this.initialItemsCount = 0,
  });

  @override
  State<ContinuousBarcodeScannerScreen> createState() =>
      _ContinuousBarcodeScannerScreenState();
}

class _ContinuousBarcodeScannerScreenState
    extends State<ContinuousBarcodeScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _torchOn = false;
  String? _lastCode;
  DateTime? _lastScanAt;
  String? _lastMessage;
  bool _lastSuccess = true;
  int _scannedCount = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _scannedCount = widget.initialItemsCount;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleDetect(BarcodeCapture capture) async {
    if (_busy) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue?.trim() ?? '')
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    if (raw.isEmpty) return;

    final now = DateTime.now();
    if (_lastCode == raw &&
        _lastScanAt != null &&
        now.difference(_lastScanAt!).inMilliseconds < 1400) {
      return;
    }

    _busy = true;
    _lastCode = raw;
    _lastScanAt = now;

    try {
      final addedName = await widget.onBarcodeScanned(raw);
      if (addedName != null) {
        HapticFeedback.mediumImpact();
        if (mounted) {
          setState(() {
            _scannedCount += 1;
            _lastSuccess = true;
            _lastMessage = 'Agregado: $addedName';
          });
        }
      } else {
        HapticFeedback.heavyImpact();
        if (mounted) {
          setState(() {
            _lastSuccess = false;
            _lastMessage = 'Código "$raw" no encontrado en catálogo';
          });
        }
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Escáner Continuo Tienda'),
        actions: [
          IconButton(
            tooltip: 'Linterna',
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: () async {
              await _controller.toggleTorch();
              if (mounted) setState(() => _torchOn = !_torchOn);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _handleDetect,
          ),
          Center(
            child: Container(
              width: 270,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: primary, width: 3),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_lastMessage != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: _lastSuccess ? Colors.green.shade700 : Colors.orange.shade800,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _lastSuccess ? Icons.check_circle : Icons.warning_amber_rounded,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _lastMessage!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.shopping_cart_checkout_rounded),
                    label: Text('Volver al Carrito ($_scannedCount ítems)'),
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
