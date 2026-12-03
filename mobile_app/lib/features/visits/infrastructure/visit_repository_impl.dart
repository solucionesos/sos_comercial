import 'package:hive/hive.dart';
import '../../../core/network/api_client.dart';

class VisitRepositoryImpl {
  final ApiClient _apiClient;
  final Box _offlineVisitsBox;

  VisitRepositoryImpl(this._apiClient, this._offlineVisitsBox);

  Future<void> submitVisit(Map<String, dynamic> visitData) async {
    try {
      final response = await _apiClient.post('/api/v1/visits', data: visitData);
      if (response['status'] != 'success') {
        throw Exception(response['message']);
      }
    } catch (_) {
      await _saveOffline(visitData);
    }
  }

  Future<void> _saveOffline(Map<String, dynamic> visitData) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    await _offlineVisitsBox.put('visit_$timestamp', visitData);
  }

  /// Sincroniza visitas locales usando los mapeos de llaves generados por pedidos/recaudos
  Future<void> syncOfflineVisits(
    Map<String, int> orderMappings,
    Map<String, int> paymentMappings,
  ) async {
    final keys = _offlineVisitsBox.keys.toList();
    for (var key in keys) {
      final visitData = Map<String, dynamic>.from(_offlineVisitsBox.get(key));
      
      // Resolver llaves de pedidos offline si aplican
      final localOrderKey = visitData['local_order_key'] as String?;
      int? resolvedOrderId = visitData['order_id'] as int?;
      if (localOrderKey != null && resolvedOrderId == null) {
        if (orderMappings.containsKey(localOrderKey)) {
          resolvedOrderId = orderMappings[localOrderKey];
        } else {
          // Si el pedido no se sincronizó con éxito todavía, saltamos esta visita para no romper integridad
          continue;
        }
      }

      // Resolver llaves de recaudos offline si aplican
      final localPaymentKey = visitData['local_payment_key'] as String?;
      int? resolvedPaymentId = visitData['payment_id'] as int?;
      if (localPaymentKey != null && resolvedPaymentId == null) {
        if (paymentMappings.containsKey(localPaymentKey)) {
          resolvedPaymentId = paymentMappings[localPaymentKey];
        } else {
          // Si el recaudo no se sincronizó con éxito todavía, saltamos esta visita
          continue;
        }
      }

      // Preparar payload de envío a Odoo
      final payload = {
        'partner_id': visitData['partner_id'],
        'latitude': visitData['latitude'],
        'longitude': visitData['longitude'],
        'concept_id': visitData['concept_id'],
        'description': visitData['description'],
        'order_id': resolvedOrderId,
        'payment_id': resolvedPaymentId,
      };

      try {
        final response = await _apiClient.post('/api/v1/visits', data: payload);
        if (response['status'] == 'success') {
          await _offlineVisitsBox.delete(key);
        }
      } catch (_) {
        // Ignorar hasta el próximo intento
      }
    }
  }
}
