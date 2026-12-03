import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../core/database/hive_setup.dart';
import '../../customers/domain/entities/customer.dart';
import '../infrastructure/payment_repository_impl.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _paymentRepo = GetIt.instance<PaymentRepositoryImpl>();

  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  Customer? _passedCustomer;

  final _amountController = TextEditingController();
  final _refController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Customer) {
      _passedCustomer = args;
      _selectedCustomer = args;
    }
  }

  void _loadCustomers() {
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
      if (_passedCustomer != null) {
        _selectedCustomer = _customers.firstWhere(
          (c) => c.id == _passedCustomer!.id,
          orElse: () => _passedCustomer!,
        );
      } else if (_customers.isNotEmpty) {
        _selectedCustomer = _customers.first;
      }
    });
  }

  Future<void> _submitPayment() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione un cliente'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSaving = true);

    final paymentData = {
      'partner_id': _selectedCustomer!.id,
      'amount': double.parse(_amountController.text.trim()),
      'reference': _refController.text.trim().isEmpty ? 'Abono desde App Móvil' : _refController.text.trim(),
    };

    try {
      final res = await _paymentRepo.submitPayment(paymentData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recaudo registrado (Sincronizado o guardado offline)'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, res); // Return results map
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al registrar recaudo: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _refController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Recaudo')),
      body: _customers.isEmpty
          ? const Center(child: Text('Cargue primero el directorio de clientes.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cliente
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
                      onChanged: _passedCustomer != null
                          ? null
                          : (val) {
                              setState(() => _selectedCustomer = val);
                            },
                    ),
                    const SizedBox(height: 16),

                    // Información de Cartera Actual
                    if (_selectedCustomer != null)
                      Card(
                        color: _selectedCustomer!.overdue ? Colors.red.withOpacity(0.05) : primaryColor.withOpacity(0.05),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: _selectedCustomer!.overdue ? Colors.red.withOpacity(0.4) : primaryColor.withOpacity(0.2),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Saldo en Cartera:',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '\$${_selectedCustomer!.debt.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedCustomer!.overdue ? Colors.red : primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Monto a Recaudar
                    const Text('Monto a Pagar (\$)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        hintText: '0.00',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Ingrese el monto a pagar';
                        }
                        final val = double.tryParse(v.trim());
                        if (val == null || val <= 0) {
                          return 'Ingrese un monto mayor a cero';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Referencia
                    const Text('Referencia / Concepto', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _refController,
                      decoration: const InputDecoration(
                        hintText: 'Ej. Efectivo, Cheque #1234, Transferencia',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.receipt_long),
                      ),
                      validator: (v) => null,
                    ),
                    const SizedBox(height: 40),

                    // Botón de Envío
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _submitPayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _isSaving
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Asentar Recaudo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
