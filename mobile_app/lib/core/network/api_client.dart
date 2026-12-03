import 'package:dio/dio.dart';

import '../config/license_models.dart';

class ApiException implements Exception {
  final String code;
  final String message;
  final int? statusCode;

  ApiException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class ApiResponse {
  final dynamic data;
  final Map<String, dynamic> meta;

  const ApiResponse({required this.data, required this.meta});
}

class ApiClient {
  final Dio _dio;

  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
                validateStatus: (status) => status != null && status < 600,
              ),
            );

  /// Paso 1: Consulta licencia, módulos contratados, branding y URL Odoo en sos_cloud_panel.
  Future<LicenseProfile> bootstrapLicense({
    required String licenseServerUrl,
    required String companyCode,
    required String deviceId,
    String appVersion = '2.0.0',
  }) async {
    final cleanBase = licenseServerUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final resp = await _safeRequest(
      () => _dio.post(
        '$cleanBase/api/sos-comercial/bootstrap',
        data: {
          'company_code': companyCode.trim().toUpperCase(),
          'app_version': appVersion,
          'device_id': deviceId,
        },
      ),
    );
    return LicenseProfile.fromJson(Map<String, dynamic>.from(resp.data as Map));
  }

  /// Paso 2: Autenticación Bearer Token contra Odoo v2 (/api/v2/sos-comercial/auth/login).
  Future<({String accessToken, SessionUser user})> loginOdoo({
    required String odooBaseUrl,
    required String database,
    required String login,
    required String password,
    required String deviceId,
    String deviceName = 'Android',
  }) async {
    final cleanBase = odooBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final resp = await _safeRequest(
      () => _dio.post(
        '$cleanBase/api/v2/sos-comercial/auth/login',
        data: {
          'database': database,
          'login': login.trim(),
          'password': password,
          'device_id': deviceId,
          'device_name': deviceName,
        },
      ),
    );
    final map = Map<String, dynamic>.from(resp.data as Map);
    final token = (map['access_token'] ?? '').toString();
    final user = SessionUser.fromJson(
      Map<String, dynamic>.from(map['user'] as Map),
    );
    return (accessToken: token, user: user);
  }

  Future<ApiResponse> getOdoo({
    required String odooBaseUrl,
    required String database,
    required String accessToken,
    required String path,
    Map<String, dynamic>? queryParameters,
  }) {
    final cleanBase = odooBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final params = <String, dynamic>{
      'db': database,
      if (queryParameters != null) ...queryParameters,
    };
    return _safeRequest(
      () => _dio.get(
        '$cleanBase$path',
        queryParameters: params,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'X-Odoo-Database': database,
          },
        ),
      ),
    );
  }

  Future<ApiResponse> postOdoo({
    required String odooBaseUrl,
    required String database,
    required String accessToken,
    required String path,
    required Map<String, dynamic> data,
  }) {
    final cleanBase = odooBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    return _safeRequest(
      () => _dio.post(
        '$cleanBase$path',
        queryParameters: {'db': database},
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'X-Odoo-Database': database,
          },
        ),
      ),
    );
  }

  Future<ApiResponse> _safeRequest(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      final status = response.statusCode ?? 500;
      final body = response.data;

      if (body is Map) {
        final map = Map<String, dynamic>.from(body);
        if (map['ok'] == true) {
          return ApiResponse(
            data: map['data'],
            meta: map['meta'] is Map
                ? Map<String, dynamic>.from(map['meta'] as Map)
                : const {},
          );
        }
        final err = map['error'] is Map
            ? Map<String, dynamic>.from(map['error'] as Map)
            : const {};
        throw ApiException(
          code: (err['code'] ?? 'HTTP_$status').toString(),
          message: (err['message'] ?? 'Error del servidor ($status).').toString(),
          statusCode: status,
        );
      }

      throw ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Respuesta inesperada del servidor (HTTP $status).',
        statusCode: status,
      );
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw ApiException(
          code: 'TIMEOUT',
          message: 'Tiempo de espera agotado. Verifique su conexión a internet.',
        );
      }
      throw ApiException(
        code: 'NETWORK_ERROR',
        message: 'No fue posible conectar con el servidor. Verifique la red.',
      );
    }
  }
}
