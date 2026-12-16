import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/database/app_database.dart';
import '../../../core/location/gps_service.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/signature_pad_dialog.dart';
import '../../../core/widgets/voice_mic_button.dart';

final visitConceptsProvider = StreamProvider<List<VisitConcept>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.visitConcepts)
        ..where((t) => t.active.equals(true))
        ..orderBy([(t) => OrderingTerm.asc(t.sequence), (t) => OrderingTerm.asc(t.name)]))
      .watch();
});

class VisitFlowScreen extends ConsumerStatefulWidget {
  final Customer customer;

  const VisitFlowScreen({super.key, required this.customer});

  @override
  ConsumerState<VisitFlowScreen> createState() => _VisitFlowScreenState();
}

class _VisitFlowScreenState extends ConsumerState<VisitFlowScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesCtrl = TextEditingController();
  final _picker = ImagePicker();

  int? _selectedConceptId;
  String? _linkedTxUuid;
  String? _linkedTxLabel;

  DateTime? _checkinTime;
  double? _lat;
  double? _lon;
  double? _accuracy;
  bool _locating = false;

  Uint8List? _photoBytes;
  String? _photoBase64;
  SignatureResult? _signature;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _checkinTime = DateTime.now().toUtc();
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _captureGps() async {
    setState(() => _locating = true);
    try {
      final pos = await GpsService.captureCurrentPosition();
      setState(() {
        _lat = pos.latitude;
        _lon = pos.longitude;
        _accuracy = pos.accuracy;
        _checkinTime ??= DateTime.now().toUtc();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ubicación GPS capturada correctamente.'),
            backgroundColor: Colors.green,
          ),
        );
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
    setState(() {
      _photoBytes = bytes;
      _photoBase64 = base64Encode(bytes);
    });
  }

  Future<void> _launchAction(VisitConcept concept) async {
    if (concept.actionType == 'order') {
      final res = await context.push<Map<String, dynamic>>(
        '/orders',
        extra: widget.customer,
      );
      if (res != null && res['client_uuid'] != null) {
        setState(() {
          _linkedTxUuid = res['client_uuid'].toString();
          _linkedTxLabel = res['summary']?.toString() ?? 'Pedido adjunto';
        });
      }
    } else if (concept.actionType == 'payment') {
      final res = await context.push<Map<String, dynamic>>(
        '/payments',
        extra: widget.customer,
      );
      if (res != null && res['client_uuid'] != null) {
        setState(() {
          _linkedTxUuid = res['client_uuid'].toString();
          _linkedTxLabel = res['summary']?.toString() ?? 'Recaudo adjunto';
        });
      }
    }
  }

  Future<void> _saveVisit(VisitConcept concept) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final sessionState = ref.read(sessionControllerProvider);
    final policy = sessionState.appPolicy;

    if (policy.requireGpsVisit && (_lat == null || _lon == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Capture primero la ubicación GPS de la visita.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if ((concept.actionType == 'order' || concept.actionType == 'payment') &&
        _linkedTxUuid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            concept.actionType == 'order'
                ? 'Debe registrar el pedido antes de finalizar la visita.'
                : 'Debe registrar el recaudo antes de finalizar la visita.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final allowPhotos = sessionState.license?.modules.visitPhotos == true;
    final photoRequired = policy.requirePhotoVisit || concept.requiresPhoto;
    if (allowPhotos && photoRequired && _photoBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe tomar una foto de evidencia para finalizar la visita.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (policy.requireSignatureVisit && _signature == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe capturar la firma digital del cliente para finalizar la visita.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final sync = ref.read(outboxSyncServiceProvider);
      final checkout = DateTime.now().toUtc();

      await sync.enqueue(
        entityType: 'visit',
        summaryTitle: 'Visita ${concept.name} · ${widget.customer.name}',
        dependsOnUuid: _linkedTxUuid,
        payload: {
          'partner_id': widget.customer.id,
          'concept_id': concept.id,
          'checkin_time': (_checkinTime ?? checkout).toIso8601String(),
          'checkout_time': checkout.toIso8601String(),
          'latitude': _lat,
          'longitude': _lon,
          'accuracy_meters': _accuracy ?? 0.0,
          'description': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          'evidence_base64': allowPhotos ? _photoBase64 : null,
          'signature_base64': _signature?.base64,
        },
      );

      final session = ref.read(sessionControllerProvider);
      if (session.license != null && session.accessToken != null) {
        await sync
            .pushOutbox(license: session.license!, accessToken: session.accessToken!)
            .catchError((_) => (ok: 0, failed: 0));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Visita registrada correctamente.'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conceptsAsync = ref.watch(visitConceptsProvider);
    final session = ref.watch(sessionControllerProvider);
    final mods = session.license?.modules;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Reportar Visita GPS')),
      body: conceptsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error cargando conceptos: $err')),
        data: (rawConcepts) {
          // Filtrar conceptos según los módulos habilitados en la licencia
          final concepts = rawConcepts.where((c) {
            if (c.actionType == 'order' && mods?.orders != true) return false;
            if (c.actionType == 'payment' && mods?.paymentsPortfolio != true) return false;
            return true;
          }).toList();

          if (concepts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay conceptos de visita disponibles.\nPresione "Sincronizar" en el inicio.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (_selectedConceptId == null || !concepts.any((c) => c.id == _selectedConceptId)) {
            _selectedConceptId = concepts.first.id;
          }
          final selected = concepts.firstWhere((c) => c.id == _selectedConceptId);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        child: const Icon(Icons.business_rounded),
                      ),
                      title: Text(
                        widget.customer.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        [widget.customer.street, widget.customer.city]
                            .where((s) => s.isNotEmpty)
                            .join(' · '),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text('Concepto de Visita', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _selectedConceptId,
                    isExpanded: true,
                    items: concepts
                        .map((c) => DropdownMenuItem<int>(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedConceptId = val;
                        _linkedTxUuid = null;
                        _linkedTxLabel = null;
                      });
                    },
                  ),
                  const SizedBox(height: 18),

                  // Acción dinámica controlada por action_type (no por nombre)
                  if (selected.actionType == 'order' || selected.actionType == 'payment') ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              selected.actionType == 'order'
                                  ? 'Toma de Pedido'
                                  : 'Recaudo de Cartera',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 8),
                            if (_linkedTxUuid != null)
                              Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _linkedTxLabel ?? 'Registro adjunto',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                selected.actionType == 'order'
                                    ? 'Abra el carrito para registrar el pedido del cliente.'
                                    : 'Consulte las facturas pendientes y registre el abono.',
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                              ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: () => _launchAction(selected),
                              icon: Icon(
                                selected.actionType == 'order'
                                    ? Icons.shopping_cart_rounded
                                    : Icons.payments_rounded,
                              ),
                              label: Text(
                                selected.actionType == 'order'
                                    ? (_linkedTxUuid != null ? 'Cambiar Pedido' : 'Abrir Carrito de Pedido')
                                    : (_linkedTxUuid != null ? 'Cambiar Recaudo' : 'Registrar Recaudo'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Notas / Observaciones
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: selected.requiresNotes || selected.actionType == 'note'
                          ? 'Descripción / Observaciones *'
                          : 'Observaciones adicionales (opcional)',
                      suffixIcon: VoiceMicButton(
                        controller: _notesCtrl,
                        tooltip: 'Dictar observaciones',
                      ),
                    ),
                    validator: (v) {
                      if ((selected.requiresNotes || selected.actionType == 'note') &&
                          (v == null || v.trim().isEmpty)) {
                        return 'Ingrese las observaciones de la visita';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Evidencia fotográfica (solo si el módulo visit_photos está activo)
                  if (mods?.visitPhotos == true) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              (selected.requiresPhoto || session.appPolicy.requirePhotoVisit)
                                  ? 'Evidencia Fotográfica *'
                                  : 'Evidencia Fotográfica (opcional)',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            if (_photoBytes != null) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.memory(_photoBytes!, height: 180, fit: BoxFit.cover),
                              ),
                              const SizedBox(height: 10),
                            ],
                            OutlinedButton.icon(
                              onPressed: _capturePhoto,
                              icon: const Icon(Icons.camera_alt_rounded),
                              label: Text(_photoBytes != null ? 'Tomar otra foto' : 'Tomar Foto'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Firma Digital del Cliente (opcional)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            session.appPolicy.requireSignatureVisit
                                ? 'Firma Digital del Cliente (obligatorio) *'
                                : 'Firma Digital del Cliente (opcional)',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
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
                              final sig = await SignaturePadDialog.show(context);
                              if (sig != null && mounted) setState(() => _signature = sig);
                            },
                            icon: Icon(
                              _signature != null ? Icons.verified_rounded : Icons.draw_rounded,
                              color: _signature != null ? Colors.green : null,
                            ),
                            label: Text(_signature != null ? 'Cambiar Firma' : 'Capturar Firma'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Check-in GPS
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            session.appPolicy.requireGpsVisit
                                ? 'Ubicación GPS (Obligatorio) *'
                                : 'Ubicación GPS (opcional)',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _lat != null
                                ? 'Lat: ${_lat!.toStringAsFixed(6)} · Lon: ${_lon!.toStringAsFixed(6)}'
                                    '${_accuracy != null ? ' (±${_accuracy!.toStringAsFixed(0)}m)' : ''}'
                                : 'Aún no ha capturado coordenadas GPS.',
                            style: TextStyle(
                              color: _lat != null ? Colors.green.shade700 : Colors.grey.shade700,
                              fontWeight: _lat != null ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _locating ? null : _captureGps,
                            icon: _locating
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.my_location_rounded),
                            label: Text(_lat != null ? 'Actualizar GPS' : 'Capturar GPS de Visita'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: _saving ? null : () => _saveVisit(selected),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Finalizar y Guardar Visita'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
