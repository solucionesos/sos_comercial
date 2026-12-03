import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../core/database/hive_setup.dart';
import '../../customers/domain/entities/customer.dart';
import '../../catalog/domain/entities/product.dart';
import '../infrastructure/order_repository_impl.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _orderRepo = GetIt.instance<OrderRepositoryImpl>();

  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  Customer? _passedCustomer;

  List<Product> _products = [];
  final Map<int, int> _cart = {}; // Map of productId -> quantity
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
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

  void _loadData() {
    // Cargar Clientes
    final custBox = HiveSetup.customersBox;
    final List<Customer> loadedCustomers = [];
    for (var key in custBox.keys) {
      final data = custBox.get(key);
      if (data != null) {
        loadedCustomers.add(Customer.fromJson(Map<String, dynamic>.from(data)));
      }
    }

    // Cargar Catálogo
    final catBox = HiveSetup.catalogBox;
    final List<Product> loadedProducts = [];
    for (var key in catBox.keys) {
      final data = catBox.get(key);
      if (data != null) {
        loadedProducts.add(Product.fromJson(Map<String, dynamic>.from(data)));
      }
    }

    setState(() {
      _customers = loadedCustomers;
      _products = loadedProducts;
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

  void _addToCart(int productId) {
    setState(() {
      _cart[productId] = (_cart[productId] ?? 0) + 1;
    });
  }

  void _removeFromCart(int productId) {
    setState(() {
      if (_cart.containsKey(productId)) {
        if (_cart[productId] == 1) {
          _cart.remove(productId);
        } else {
          _cart[productId] = _cart[productId]! - 1;
        }
      }
    });
  }

  double _calculateTotal() {
    double total = 0.0;
    _cart.forEach((id, qty) {
      final prod = _products.firstWhere((p) => p.id == id);
      total += prod.listPrice * qty;
    });
    return total;
  }

  Future<void> _submitOrder() async {
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione un cliente'), backgroundColor: Colors.red),
      );
      return;
    }
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agregue al menos un producto al carrito'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSaving = true);

    // Preparar líneas del pedido
    final List<Map<String, dynamic>> lines = [];
    _cart.forEach((id, qty) {
      final prod = _products.firstWhere((p) => p.id == id);
      lines.add({
        'product_id': prod.id,
        'quantity': qty,
        'price_unit': prod.listPrice,
      });
    });

    final orderData = {
      'partner_id': _selectedCustomer!.id,
      'lines': lines,
    };

    try {
      final res = await _orderRepo.submitOrder(orderData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido procesado (Sincronizado o en cola offline)'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, res);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al procesar: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(title: const Text('Generar Pedido')),
      body: _customers.isEmpty || _products.isEmpty
          ? const Center(child: Text('Cargue primero el Catálogo y Clientes.'))
          : Column(
              children: [
                // Selector de Cliente superior
                Container(
                  padding: const EdgeInsets.all(16.0),
                  color: primaryColor.withOpacity(0.05),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cliente', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<Customer>(
                        value: _selectedCustomer,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          fillColor: Colors.white,
                          filled: true,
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
                    ],
                  ),
                ),

                // Lista de Productos del Catálogo
                Expanded(
                  child: ListView.builder(
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final p = _products[index];
                      final qtyInCart = _cart[p.id] ?? 0;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              // Detalle de Producto
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'SKU: ${p.defaultCode} | Categ: ${p.category}',
                                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${p.listPrice.toStringAsFixed(2)} | Stock: ${p.qtyAvailable.toStringAsFixed(0)}',
                                      style: TextStyle(fontWeight: FontWeight.w600, color: primaryColor),
                                    ),
                                  ],
                                ),
                              ),

                              // Control de Carrito (+ / -)
                              Row(
                                children: [
                                  if (qtyInCart > 0) ...[
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                      onPressed: () => _removeFromCart(p.id),
                                    ),
                                    Text(
                                      '$qtyInCart',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                    onPressed: () => _addToCart(p.id),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Panel inferior del Total y Compra
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, -2))
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total del Pedido:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text(
                              '\$${_calculateTotal().toStringAsFixed(2)}',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _submitOrder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: _isSaving
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('Confirmar Pedido', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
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
