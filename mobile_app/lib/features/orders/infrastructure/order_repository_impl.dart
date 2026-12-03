import 'package:hive/hive.dart';
import '../../../core/network/api_client.dart';

class OrderRepositoryImpl {
  final ApiClient _apiClient;
  final Box _offlineOrdersBox;

  OrderRepositoryImpl(this._apiClient, this._offlineOrdersBox);

  /// Envía el pedido a Odoo o lo guarda localmente, retornando la referencia/ID.
  Future<Map<String, dynamic>> submitOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await _apiClient.post('/api/v1/orders', data: orderData);
      if (response['status'] == 'success') {
        return {
          'online': true,
          'id': response['order_id'], // ID real de Odoo (int)
        };
      }
      throw Exception(response['message']);
    } catch (_) {
      final localKey = await _saveOffline(orderData);
      return {
        'online': false,
        'id': localKey, // Llave local de Hive (String)
      };
    }
  }

  Future<String> _saveOffline(Map<String, dynamic> orderData) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final key = 'order_$timestamp';
    await _offlineOrdersBox.put(key, orderData);
    return key;
  }

  /// Sincroniza pedidos locales y retorna mapa de localKey -> realOdooId
  Future<Map<String, int>> syncOfflineOrders() async {
    final Map<String, int> mappings = {};
    final keys = _offlineOrdersBox.keys.toList();
    for (var key in keys) {
      final orderData = Map<String, dynamic>.from(_offlineOrdersBox.get(key));
      try {
        final response = await _apiClient.post('/api/v1/orders', data: orderData);
        if (response['status'] == 'success') {
          final int odooId = response['order_id'];
          mappings[key.toString()] = odooId;
          await _offlineOrdersBox.delete(key);
        }
      } catch (_) {
        // Ignorar hasta el próximo intento
      }
    }
    return mappings;
  }
}
