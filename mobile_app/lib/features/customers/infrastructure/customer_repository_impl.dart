import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import '../../../core/network/api_client.dart';
import '../domain/entities/customer.dart';

class CustomerRepositoryImpl {
  final ApiClient _apiClient;
  final Box _customersBox;

  CustomerRepositoryImpl(this._apiClient, this._customersBox);

  Future<List<Customer>> getCustomers() async {
    try {
      final responseData = await _apiClient.post('/api/v1/customers');

      if (responseData['status'] == 'success') {
        final List<dynamic> data = responseData['data'] as List<dynamic>;
        final customers = data
            .map((json) => Customer.fromJson(json as Map<String, dynamic>))
            .toList();

        await _customersBox.clear();
        for (var c in customers) {
          await _customersBox.put(c.id, c.toJson());
        }

        return customers;
      } else {
        throw Exception('Servidor: ${responseData['message'] ?? responseData.toString()}');
      }
    } on DioException catch (e) {
      if (_customersBox.isNotEmpty) return _getCustomersFromCache();
      throw Exception(_describeDioError(e));
    } catch (e) {
      if (_customersBox.isNotEmpty) return _getCustomersFromCache();
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  String _describeDioError(DioException e) {
    if (e.response != null) {
      return 'HTTP ${e.response!.statusCode}: ${e.response!.statusMessage}';
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Tiempo de conexión agotado.';
      case DioExceptionType.connectionError:
        return 'No se pudo conectar con el servidor Odoo.';
      default:
        return e.message ?? 'Error de red (${e.type})';
    }
  }

  List<Customer> _getCustomersFromCache() {
    return _customersBox.keys
        .map((key) => _customersBox.get(key))
        .where((v) => v != null)
        .map((v) => Customer.fromJson(Map<String, dynamic>.from(v)))
        .toList();
  }
}
