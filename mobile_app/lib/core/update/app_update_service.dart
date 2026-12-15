import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../config/license_models.dart';

/// Servicio de actualización automática OTA (sin Play Store).
/// Consulta `/api/sos-comercial/version` en sos_cloud_panel, descarga el APK
/// con barra de progreso, verifica SHA-256 y abre el instalador nativo de Android.
class AppUpdateService {
  static bool _checkedThisSession = false;

  static Future<void> checkAndPrompt(
    BuildContext context, {
    required String licenseServerUrl,
    AppUpdateInfo? fallbackInfo,
    bool manualCheck = false,
  }) async {
    if (!manualCheck && _checkedThisSession) return;
    _checkedThisSession = true;

    try {
      final pkg = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(pkg.buildNumber) ?? 1;
      final currentVersion = pkg.version;

      AppUpdateInfo? latest = await _fetchLatest(licenseServerUrl);
      latest ??= fallbackInfo;

      if (!context.mounted) return;

      if (latest == null || latest.apkUrl.isEmpty || latest.buildNumber <= currentBuild) {
        if (manualCheck) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ya tienes la última versión instalada (v$currentVersion #$currentBuild).'),
              backgroundColor: Colors.green,
            ),
          );
        }
        return;
      }

      final mandatory = latest.forceUpdate || currentBuild < latest.minSupportedBuild;
      await showDialog<void>(
        context: context,
        barrierDismissible: !mandatory,
        builder: (_) => _UpdateDialog(
          currentVersion: currentVersion,
          currentBuild: currentBuild,
          update: latest!,
          mandatory: mandatory,
        ),
      );
    } catch (_) {
      if (manualCheck && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo verificar actualizaciones. Revisa tu conexión.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  static Future<AppUpdateInfo?> _fetchLatest(String licenseServerUrl) async {
    final cleanBase = licenseServerUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleanBase.isEmpty) return null;
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      final resp = await dio.get('$cleanBase/api/sos-comercial/version');
      if (resp.statusCode == 200 && resp.data is Map) {
        final map = Map<String, dynamic>.from(resp.data as Map);
        if (map['ok'] == true && map['data'] is Map) {
          return AppUpdateInfo.fromJson(Map<String, dynamic>.from(map['data'] as Map));
        }
      }
    } catch (_) {
      // Sin conexión o servidor no disponible
    }
    return null;
  }
}

class _UpdateDialog extends StatefulWidget {
  final String currentVersion;
  final int currentBuild;
  final AppUpdateInfo update;
  final bool mandatory;

  const _UpdateDialog({
    required this.currentVersion,
    required this.currentBuild,
    required this.update,
    required this.mandatory,
  });

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  bool _downloading = false;
  double _progress = 0.0;
  String? _statusText;
  String? _error;

  Future<void> _downloadAndInstall() async {
    setState(() {
      _downloading = true;
      _progress = 0.0;
      _statusText = 'Descargando actualización...';
      _error = null;
    });

    try {
      final tmpDir = await getTemporaryDirectory();
      final apkFile = File('${tmpDir.path}/sos_comercial_update_b${widget.update.buildNumber}.apk');
      if (await apkFile.exists()) {
        await apkFile.delete();
      }

      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(minutes: 5),
        ),
      );

      await dio.download(
        widget.update.apkUrl,
        apkFile.path,
        onReceiveProgress: (received, total) {
          if (!mounted) return;
          if (total > 0) {
            final pct = (received / total).clamp(0.0, 1.0);
            setState(() {
              _progress = pct;
              _statusText = 'Descargando... ${(pct * 100).toStringAsFixed(0)}%';
            });
          }
        },
      );

      if (widget.update.sha256.isNotEmpty) {
        if (mounted) {
          setState(() => _statusText = 'Verificando integridad del paquete...');
        }
        final digest = await sha256.bind(apkFile.openRead()).first;
        if (digest.toString().toLowerCase() != widget.update.sha256.toLowerCase()) {
          await apkFile.delete();
          throw Exception('La verificación SHA-256 falló. Intenta nuevamente.');
        }
      }

      if (mounted) {
        setState(() => _statusText = 'Abriendo instalador de Android...');
      }

      final result = await OpenFilex.open(
        apkFile.path,
        type: 'application/vnd.android.package-archive',
      );
      if (result.type != ResultType.done) {
        throw Exception('No se pudo abrir el instalador: ${result.message}');
      }

      if (mounted && !widget.mandatory) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mb = widget.update.fileSize > 0
        ? '${(widget.update.fileSize / 1048576).toStringAsFixed(1)} MB'
        : '';

    return PopScope(
      canPop: !widget.mandatory && !_downloading,
      child: AlertDialog(
        title: Row(
          children: [
            Icon(Icons.system_update_rounded, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            const Expanded(child: Text('Nueva versión disponible')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'v${widget.currentVersion} (#${widget.currentBuild}) → v${widget.update.versionName} (#${widget.update.buildNumber})${mb.isNotEmpty ? ' · $mb' : ''}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              if (widget.mandatory) ...[
                const SizedBox(height: 6),
                Text(
                  'Esta actualización es obligatoria para continuar.',
                  style: TextStyle(color: Colors.red.shade700, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
              if (widget.update.changelog.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F2F0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    widget.update.changelog,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
              if (_downloading) ...[
                const SizedBox(height: 14),
                LinearProgressIndicator(value: _progress > 0 ? _progress : null),
                const SizedBox(height: 6),
                Text(
                  _statusText ?? 'Descargando...',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (!widget.mandatory && !_downloading)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Más tarde'),
            ),
          ElevatedButton.icon(
            onPressed: _downloading ? null : _downloadAndInstall,
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Actualizar ahora'),
          ),
        ],
      ),
    );
  }
}
