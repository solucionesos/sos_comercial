import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../core/database/hive_setup.dart';
import '../../../core/network/api_client.dart';
import '../../../core/location/gps_service.dart';
import '../../customers/domain/entities/customer.dart';
import '../infrastructure/visit_repository_impl.dart';

class VisitFlowScreen extends StatefulWidget {
  const VisitFlowScreen({super.key});

  @override
  State<VisitFlowScreen> createState() => _VisitFlowScreenState();
}

class _VisitFlowScreenState extends State<VisitFlowScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiClient = GetIt.instance<ApiClient>();
  final _gpsService = GpsService();
  final _visitRepo = GetIt.instance<VisitRepositoryImpl>();

  late Customer _customer;
  bool _isInit = false;

  List<Map<String, dynamic>> _concepts = [];
  Map<String, dynamic>? _selectedConcept;
  int? _selectedConceptId;

  // Estados de transacciones relacionadas
  int? _odooOrderId;
  String? _localOrderKey;
  int? _odooPaymentId;
  String? _localPaymentKey;

  final _notesController = TextEditingController();
  
  bool _isLocating = false;
  double? _latitude;
  double? _longitude;
  bool _isSaving = false;
  bool _isLoadingConcepts = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Customer) {
        _customer = args;
        _isInit = true;
        _loadConcepts();
      }
    }
  }

  Future<void> _loadConcepts() async {
    setState(() => _isLoadingConcepts = true);
    
    // Cargar caché local primero
    final box = HiveSetup.visitConceptsBox;
    final List<Map<String, dynamic>> localList = [];
    for (var key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        localList.add(Map<String, dynamic>.from(data));
      }
    }

    if (localList.isNotEmpty) {
      setState(() {
        _concepts = localList;
        _selectedConcept = _concepts.first;
        _selectedConceptId = _selectedConcept!['id'] as int;
      });
    }

    try {
      // Intentar jalar de Odoo
      final response = await _apiClient.post('/api/v1/concepts');
      if (response['status'] == 'success') {
        final List<dynamic> data = response['data'];
        final List<Map<String, dynamic>> fetched = data.map((x) => Map<String, dynamic>.from(x)).toList();

        // Actualizar caché Hive
        await box.clear();
        for (var item in fetched) {
          await box.put(item['id'], item);
        }

        setState(() {
          _concepts = fetched;
          if (_selectedConceptId == null || !fetched.any((c) => c['id'] == _selectedConceptId)) {
            _selectedConcept = fetched.isNotEmpty ? fetched.first : null;
            _selectedConceptId = _selectedConcept?['id'] as int?;
          } else {
            _selectedConcept = fetched.firstWhere((c) => c['id'] == _selectedConceptId);
          }
        });
      }
    } catch (_) {
      // Ignorar error de red si ya tenemos caché local
      if (_concepts.isEmpty) {
        // Inicializar por defecto localmente si no hay conexión ni caché
        final defaultConcepts = [
          {'id': 1, 'name': 'Toma de pedido'},
          {'id': 2, 'name': 'Recaudo'},
          {'id': 3, 'name': 'Entrega de muestras'},
          {'id': 4, 'name': 'Visita no exitosa'}
        ];
        setState(() {
          _concepts = defaultConcepts;
          _selectedConcept = defaultConcepts.first;
          _selectedConceptId = _selectedConcept!['id'] as int;
        });
      }
    } finally {
      setState(() => _isLoadingConcepts = false);
    }
  }

  Future<void> _captureLocation() async {
    setState(() => _isLocating = true);
    try {
      final pos = await _gpsService.getCurrentPosition();
      if (pos != null) {
        setState(() {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Coordenadas GPS capturadas con éxito'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error GPS: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLocating = false);
    }
  }

  bool _isConceptPedido() {
    if (_selectedConcept == null) return false;
    final name = _selectedConcept!['name'].toString().toLowerCase();
    return name.contains('pedido') || name.contains('orden');
  }

  bool _isConceptRecaudo() {
    if (_selectedConcept == null) return false;
    final name = _selectedConcept!['name'].toString().toLowerCase();
    return name.contains('recaudo') || name.contains('cobro') || name.contains('pago');
  }

  Future<void> _launchPedido() async {
    final result = await Navigator.pushNamed(context, '/orders', arguments: _customer);
    if (result is Map<String, dynamic>) {
      setState(() {
        if (result['online'] == true) {
          _odooOrderId = result['id'] as int;
          _localOrderKey = null;
        } else {
          _localOrderKey = result['id'] as String;
          _odooOrderId = null;
        }
      });
    }
  }

  Future<void> _launchRecaudo() async {
    final result = await Navigator.pushNamed(context, '/payments', arguments: _customer);
    if (result is Map<String, dynamic>) {
      setState(() {
        if (result['online'] == true) {
          _odooPaymentId = result['id'] as int;
          _localPaymentKey = null;
        } else {
          _localPaymentKey = result['id'] as String;
          _odooPaymentId = null;
        }
      });
    }
  }

  Future<void> _saveVisit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedConcept == null) return;

    if (_isConceptPedido() && _odooOrderId == null && _localOrderKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe registrar el pedido para completar esta visita'), backgroundColor: Colors.red),
      );
      return;
    }

    if (_isConceptRecaudo() && _odooPaymentId == null && _localPaymentKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe registrar el recaudo para completar esta visita'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSaving = true);

    final visitData = {
      'partner_id': _customer.id,
      'concept_id': _selectedConcept!['id'] as int,
      'latitude': _latitude ?? 0.0,
      'longitude': _longitude ?? 0.0,
      'description': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      'order_id': _odooOrderId,
      'local_order_key': _localOrderKey,
      'payment_id': _odooPaymentId,
      'local_payment_key': _localPaymentKey,
    };

    try {
      await _visitRepo.submitVisit(visitData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visita guardada exitosamente'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar visita: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInit) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(title: const Text('Reportar Visita')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ficha del Cliente
              Card(
                color: primaryColor.withOpacity(0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: primaryColor.withOpacity(0.2)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        child: const Icon(Icons.person),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_customer.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('Tlf: ${_customer.contact}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Selector de Concepto
              const Text('Concepto de la Visita', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _isLoadingConcepts && _concepts.isEmpty
                  ? const LinearProgressIndicator()
                  : DropdownButtonFormField<int>(
                      value: _selectedConceptId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: _concepts.map((c) {
                        return DropdownMenuItem<int>(
                          value: c['id'] as int,
                          child: Text(c['name'].toString()),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedConceptId = val;
                          _selectedConcept = _concepts.firstWhere((c) => c['id'] == val);
                          // Reset transacciones al cambiar concepto
                          _odooOrderId = null;
                          _localOrderKey = null;
                          _odooPaymentId = null;
                          _localPaymentKey = null;
                        });
                      },
                    ),
              const SizedBox(height: 24),

              // UI Dinámica según Concepto
              if (_isConceptPedido()) ...[
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Pedido de Venta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 12),
                        if (_odooOrderId != null || _localOrderKey != null)
                          const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Pedido adjuntado con éxito!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                            ],
                          )
                        else
                          const Text('Aún no has registrado productos para este cliente.', style: TextStyle(fontStyle: FontStyle.italic)),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _launchPedido,
                            icon: const Icon(Icons.shopping_cart),
                            label: Text(_odooOrderId != null || _localOrderKey != null ? 'Editar Pedido' : 'Abrir Carrito de Ventas'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ] else if (_isConceptRecaudo()) ...[
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Recaudo de Cartera', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 12),
                        if (_odooPaymentId != null || _localPaymentKey != null)
                          const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Pago adjuntado con éxito!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                            ],
                          )
                        else
                          const Text('Aún no has asentado cobros de cartera.', style: TextStyle(fontStyle: FontStyle.italic)),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _launchRecaudo,
                            icon: const Icon(Icons.monetization_on),
                            label: Text(_odooPaymentId != null || _localPaymentKey != null ? 'Editar Recaudo' : 'Registrar Pago de Facturas'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ] else ...[
                // Nota / Descripción para otros conceptos
                const Text('Descripción / Observaciones de la Visita', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Detalle aquí los pormenores de la visita...',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (!_isConceptPedido() && !_isConceptRecaudo() && (v == null || v.trim().isEmpty)) {
                      return 'Por favor agregue una descripción de la gestión realizada';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
              ],

              // Captura de GPS
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Ubicación del Check-in (GPS)', style: TextStyle(fontWeight: FontWeight.bold)),
                          if (_isLocating)
                            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 8),
                      if (_latitude != null && _longitude != null)
                        Text(
                          'Lat: ${_latitude!.toStringAsFixed(6)} / Lon: ${_longitude!.toStringAsFixed(6)}',
                          style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.green),
                        )
                      else
                        const Text(
                          'Requiere Check-in GPS para finalizar',
                          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                        ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isLocating ? null : _captureLocation,
                          icon: const Icon(Icons.location_on),
                          label: const Text('Capturar GPS de Visita'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Botón Guardar
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving || _latitude == null ? null : _saveVisit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Finalizar y Guardar Visita', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
