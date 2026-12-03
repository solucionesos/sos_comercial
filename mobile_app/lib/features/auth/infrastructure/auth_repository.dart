import '../../../core/network/api_client.dart';
import '../../../core/config/feature_toggle_service.dart';
import 'package:get_it/get_it.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<bool> login(String db, String username, String password) async {
    try {
      final response = await _apiClient.post(
        '/api/v1/auth/login',
        data: {
          'db': db,
          'login': username,
          'password': password,
        },
      );

      if (response['status'] == 'success') {
        final activeModules = response['active_modules'] as Map<String, dynamic>;
        final Map<String, bool> parsedModules = activeModules.map(
          (key, value) => MapEntry(key, value as bool)
        );
        final featureToggle = GetIt.instance<FeatureToggleService>();
        featureToggle.updateFeatures(parsedModules);
        return true;
      } else {
        throw Exception(response['message']);
      }
    } catch (e) {
      throw Exception('Error de conexión o autenticación: $e');
    }
  }
}
