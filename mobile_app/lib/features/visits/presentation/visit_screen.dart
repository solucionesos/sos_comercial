import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../core/database/hive_setup.dart';
import '../../../core/location/gps_service.dart';
import '../../customers/domain/entities/customer.dart';
import '../infrastructure/visit_repository_impl.dart';

class VisitScreen extends StatefulWidget {
  const VisitScreen({super.key});

  @override
  State<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends State<VisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gpsService = GpsService();
  final _visitRepo = GetIt.instance<VisitRepositoryImpl>();

  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  String _category = 'Venta';
  final _reasonController = TextEditingController();
  
  bool _isLocating = false;
  double? _latitude;
  double? _longitude;
  bool _isSaving = false;

  final List<String> _categories = ['Venta', 'Cobro', 'No Venta'];

  @override
  void initState() {
    super.initState();
    _loadCustomersFromCache();
  }

  void _loadCustomersFromCache() {
    final box = HiveSetup.customersBox;
    final List<Customer> loaded = [];
    for (var key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        loaded.add(Customer.fromJson(Map<String, dynamic>.from(data)));
      }
    }
    setState(() {
      _customers = loaded;
      if (_customers.isNotEmpty) {
        _selectedCustomer = _customers.first;
      }
    });
  }

  Future<void> _captureLocation() async {
    setState(() {
      _isLocating = true;
    });

    try {
      final pos = await _gpsService.getCurrentPosition();
      if (pos != null) {
        setState(() {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Coordenadas capturadas con éxito'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error GPS: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _isLocating = false;
      });
    }
  }

  Future<void> _saveVisit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione un cliente'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSaving = true);

    final visitData = {
      'partner_id': _selectedCustomer!.id,
      'latitude': _latitude ?? 0.0,
      'longitude': _longitude ?? 0.0,
      'category': _category,
      'no_sale_reason': _category == 'No Venta' ? _reasonController.text.trim() : null,
      'evidence_image_base64': null, // Opcional, para el MVP se puede dejar nulo
    };

    try {
      await _visitRepo.submitVisit(visitData);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visita registrada (Sincronizada o guardada offline)'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Visita')),
      body: _customers.isEmpty
          ? const Center(child: Text('Cargue primero el directorio de clientes.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selección de cliente
                    const Text('Cliente', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<Customer>(
                      value: _selectedCustomer,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: _customers.map((c) {
                        return DropdownMenuItem<Customer>(
                          value: c,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedCustomer = val);
                      },
                    ),
                    const SizedBox(height: 20),

                    // Categoría
                    const Text('Categoría de Visita', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: _categories.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat,
                          child: Text(cat),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _category = val ?? 'Venta');
                      },
                    ),
                    const SizedBox(height: 20),

                    // Razón de no venta (si aplica)
                    if (_category == 'No Venta') ...[
                      const Text('Motivo de No Venta', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _reasonController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Justificación por la cual no se realizó venta...',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          if (_category == 'No Venta' && (v == null || v.trim().isEmpty)) {
                            return 'Por favor ingrese el motivo';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Geolocalización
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
                                const Text(
                                  'Registro de Ubicación (GPS)',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                if (_isLocating)
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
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
                                'Aún sin capturar coordenadas GPS',
                                style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                              ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _isLocating ? null : _captureLocation,
                                icon: const Icon(Icons.gps_fixed),
                                label: const Text('Capturar GPS Actual'),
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
                    const SizedBox(height: 40),

                    // Botón Guardar
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveVisit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _isSaving
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Registrar y Guardar Visita', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
