import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';

/// Caché en memoria de miniaturas de productos por ID para evitar recargas en la grilla POS.
class ProductImageCache {
  static final Map<int, Uint8List?> _cache = {};
  static final Map<int, Future<Uint8List?>> _inFlight = {};

  static Uint8List? get(int productId) => _cache[productId];
  static bool contains(int productId) => _cache.containsKey(productId);

  static Future<Uint8List?> fetch({
    required int productId,
    required String odooBaseUrl,
    required String database,
    required String accessToken,
    String? sessionCookie,
  }) {
    if (_cache.containsKey(productId)) {
      return Future.value(_cache[productId]);
    }
    if (_inFlight.containsKey(productId)) {
      return _inFlight[productId]!;
    }

    final future = _download(
      productId: productId,
      odooBaseUrl: odooBaseUrl,
      database: database,
      accessToken: accessToken,
      sessionCookie: sessionCookie,
    );
    _inFlight[productId] = future;
    future.whenComplete(() => _inFlight.remove(productId));
    return future;
  }

  static Future<Uint8List?> _download({
    required int productId,
    required String odooBaseUrl,
    required String database,
    required String accessToken,
    String? sessionCookie,
  }) async {
    try {
      final cleanBase = odooBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 12),
          responseType: ResponseType.bytes,
          validateStatus: (s) => s != null && s < 500,
        ),
      );
      final resp = await dio.get<List<int>>(
        '$cleanBase/api/v2/sos-comercial/catalog/$productId/image',
        queryParameters: {'db': database},
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'X-Odoo-Database': database,
            if (sessionCookie != null) 'Cookie': 'session_id=$sessionCookie',
          },
        ),
      );
      if (resp.statusCode == 200 && resp.data != null && resp.data!.isNotEmpty) {
        final bytes = Uint8List.fromList(resp.data!);
        _cache[productId] = bytes;
        return bytes;
      }
      _cache[productId] = null;
      return null;
    } catch (_) {
      return null;
    }
  }
}

/// Miniatura autenticada de producto Odoo con caché en memoria y placeholder limpio.
class ProductThumbnail extends ConsumerStatefulWidget {
  final int productId;
  final bool hasImage;
  final String productName;
  final BoxFit fit;

  const ProductThumbnail({
    super.key,
    required this.productId,
    required this.hasImage,
    required this.productName,
    this.fit = BoxFit.cover,
  });

  @override
  ConsumerState<ProductThumbnail> createState() => _ProductThumbnailState();
}

class _ProductThumbnailState extends ConsumerState<ProductThumbnail> {
  Uint8List? _bytes;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ProductThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId || oldWidget.hasImage != widget.hasImage) {
      _load();
    }
  }

  Future<void> _load() async {
    if (!widget.hasImage) {
      setState(() {
        _bytes = null;
        _loading = false;
      });
      return;
    }
    if (ProductImageCache.contains(widget.productId)) {
      setState(() {
        _bytes = ProductImageCache.get(widget.productId);
        _loading = false;
      });
      return;
    }
    final session = ref.read(sessionControllerProvider);
    final lic = session.license;
    final token = session.accessToken;
    if (lic == null || token == null) return;

    setState(() => _loading = true);
    final cookie = ref.read(apiClientProvider).getSessionCookie(
          lic.odoo.baseUrl,
          lic.odoo.database,
        );
    final bytes = await ProductImageCache.fetch(
      productId: widget.productId,
      odooBaseUrl: lic.odoo.baseUrl,
      database: lic.odoo.database,
      accessToken: token,
      sessionCookie: cookie,
    );
    if (mounted) {
      setState(() {
        _bytes = bytes;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bytes != null) {
      return Image.memory(
        _bytes!,
        fit: widget.fit,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
      );
    }

    final primary = Theme.of(context).colorScheme.primary;
    final initials = widget.productName
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFFF3EFEA),
      child: Center(
        child: _loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primary.withOpacity(0.5),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inventory_2_outlined, color: primary.withOpacity(0.45), size: 28),
                  if (initials.isNotEmpty)
                    Text(
                      initials,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: primary.withOpacity(0.65),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
