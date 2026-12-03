import 'package:hive/hive.dart';
import '../../../core/network/api_client.dart';

class PaymentRepositoryImpl {
  final ApiClient _apiClient;
  final Box _offlinePaymentsBox;

  PaymentRepositoryImpl(this._apiClient, this._offlinePaymentsBox);

  /// Envía el recaudo a Odoo o lo guarda localmente, retornando la referencia/ID.
  Future<Map<String, dynamic>> submitPayment(Map<String, dynamic> paymentData) async {
    try {
      final response = await _apiClient.post('/api/v1/payments', data: paymentData);
      if (response['status'] == 'success') {
        return {
          'online': true,
          'id': response['payment_id'], // ID real de Odoo (int)
        };
      }
      throw Exception(response['message']);
    } catch (_) {
      final localKey = await _saveOffline(paymentData);
      return {
        'online': false,
        'id': localKey, // Llave local de Hive (String)
      };
    }
  }

  Future<String> _saveOffline(Map<String, dynamic> paymentData) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final key = 'payment_$timestamp';
    await _offlinePaymentsBox.put(key, paymentData);
    return key;
  }

  /// Sincroniza recaudos locales y retorna mapa de localKey -> realOdooId
  Future<Map<String, int>> syncOfflinePayments() async {
    final Map<String, int> mappings = {};
    final keys = _offlinePaymentsBox.keys.toList();
    for (var key in keys) {
      final paymentData = Map<String, dynamic>.from(_offlinePaymentsBox.get(key));
      try {
        final response = await _apiClient.post('/api/v1/payments', data: paymentData);
        if (response['status'] == 'success') {
          final int odooId = response['payment_id'];
          mappings[key.toString()] = odooId;
          await _offlinePaymentsBox.delete(key);
        }
      } catch (_) {
        // Ignorar hasta el próximo intento
      }
    }
    return mappings;
  }
}
