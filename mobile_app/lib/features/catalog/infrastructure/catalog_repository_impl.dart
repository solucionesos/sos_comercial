import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_client.dart';
import '../domain/entities/product.dart';

class CatalogRepositoryImpl {
  final ApiClient _apiClient;
  final Box _catalogBox;

  CatalogRepositoryImpl(this._apiClient, this._catalogBox);

  Future<List<Product>> getProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bool includeImages = prefs.getBool('download_images') ?? false;

      final responseData = await _apiClient.post('/api/v1/catalog', data: {
        'include_images': includeImages,
      });

      if (responseData['status'] == 'success') {
        final List<dynamic> data = responseData['data'] as List<dynamic>;
        final products = data
            .map((json) => Product.fromJson(json as Map<String, dynamic>))
            .toList();

        // Guardar en caché Hive
        await _catalogBox.clear();
        for (var p in products) {
          await _catalogBox.put(p.id, p.toJson());
        }

        return products;
      } else {
        throw Exception('Servidor: ${responseData['message'] ?? responseData.toString()}');
      }
    } on DioException catch (e) {
      final msg = _describeDioError(e);
      if (_catalogBox.isNotEmpty) return _getProductsFromCache();
      throw Exception(msg);
    } catch (e) {
      if (_catalogBox.isNotEmpty) return _getProductsFromCache();
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  String _describeDioError(DioException e) {
    if (e.response != null) {
      return 'HTTP ${e.response!.statusCode}: ${e.response!.statusMessage}\n${e.response!.data ?? ''}';
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Tiempo de conexión agotado. Verifique la URL del servidor.';
      case DioExceptionType.connectionError:
        return 'No se pudo conectar con Odoo. Verifique que el servidor esté corriendo y la URL sea correcta.';
      case DioExceptionType.receiveTimeout:
        return 'El servidor tardó demasiado en responder.';
      default:
        return e.message ?? 'Error de red (${e.type})';
    }
  }

  List<Product> _getProductsFromCache() {
    return _catalogBox.keys
        .map((key) => _catalogBox.get(key))
        .where((v) => v != null)
        .map((v) => Product.fromJson(Map<String, dynamic>.from(v)))
        .toList();
  }
}
