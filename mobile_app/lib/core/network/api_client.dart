import 'dart:convert';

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
  final Map<String, String> _dbSessionCookies = {};

  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                validateStatus: (status) => status != null && status < 600,
              ),
            );

  String? getSessionCookie(String odooBaseUrl, String database) {
    final cleanBase = odooBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    return _dbSessionCookies['$cleanBase|$database'];
  }

  void _captureSessionCookie(
    Response<dynamic> response,
    String cleanBase,
    String database,
  ) {
    final setCookies = response.headers.map['set-cookie'];
    if (setCookies == null) return;
    for (final raw in setCookies) {
      if (raw.contains('session_id=')) {
        final value = raw.split('session_id=')[1].split(';')[0].trim();
        if (value.isNotEmpty) {
          _dbSessionCookies['$cleanBase|$database'] = value;
          return;
        }
      }
    }
  }

  /// En servidores Odoo multi-BD sin dbfilter, obtiene una cookie session_id
  /// vinculada a la base de datos antes de invocar /api/v2/sos-comercial/*.
  Future<String?> _ensureDbSessionCookie(
    String cleanBase,
    String database, {
    bool forceRefresh = false,
  }) async {
    final key = '$cleanBase|$database';
    if (!forceRefresh && _dbSessionCookies.containsKey(key)) {
      return _dbSessionCookies[key];
    }
    try {
      final resp = await _dio.get(
        '$cleanBase/web/login',
        queryParameters: {'db': database},
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: false,
          headers: const {'Accept': 'text/html'},
          validateStatus: (s) => s != null && s < 500,
        ),
      );
      _captureSessionCookie(resp, cleanBase, database);
      return _dbSessionCookies[key];
    } catch (_) {
      return null;
    }
  }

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
        options: Options(
          contentType: Headers.jsonContentType,
          headers: const {'Accept': 'application/json'},
        ),
      ),
    );
    return LicenseProfile.fromJson(Map<String, dynamic>.from(resp.data as Map));
  }

  /// Paso 2: Autenticación Bearer Token contra Odoo v2 (/api/v2/sos-comercial/auth/login).
  Future<({String accessToken, SessionUser user, AppPolicyConfig appPolicy})> loginOdoo({
    required String odooBaseUrl,
    required String database,
    required String login,
    required String password,
    required String deviceId,
    String deviceName = 'Android',
  }) async {
    final cleanBase = odooBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final sessionCookie =
        await _ensureDbSessionCookie(cleanBase, database, forceRefresh: true);
    final payload = jsonEncode({
      'database': database,
      'login': login.trim(),
      'password': password,
      'device_id': deviceId,
      'device_name': deviceName,
    });

    final resp = await _safeRequest(
      () async {
        final r = await _dio.post(
          '$cleanBase/api/v2/sos-comercial/auth/login',
          data: payload,
          options: Options(
            contentType: 'text/plain; charset=utf-8',
            headers: {
              'Accept': 'application/json',
              'X-Odoo-Database': database,
              if (sessionCookie != null) 'Cookie': 'session_id=$sessionCookie',
            },
          ),
        );
        // Capturar la nueva cookie rotada por request.session.authenticate()
        _captureSessionCookie(r, cleanBase, database);
        return r;
      },
    );
    final map = Map<String, dynamic>.from(resp.data as Map);
    final token = (map['access_token'] ?? '').toString();
    final user = SessionUser.fromJson(
      Map<String, dynamic>.from(map['user'] as Map),
    );
    final policy = AppPolicyConfig.fromJson(
      map['app_config'] is Map ? Map<String, dynamic>.from(map['app_config']) : null,
    );
    return (accessToken: token, user: user, appPolicy: policy);
  }

  Future<ApiResponse> getOdoo({
    required String odooBaseUrl,
    required String database,
    required String accessToken,
    required String path,
    Map<String, dynamic>? queryParameters,
  }) async {
    final cleanBase = odooBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final params = <String, dynamic>{
      'db': database,
      if (queryParameters != null) ...queryParameters,
    };

    Future<Response<dynamic>> execute(String? cookie) async {
      final r = await _dio.get(
        '$cleanBase$path',
        queryParameters: params,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $accessToken',
            'X-Odoo-Database': database,
            if (cookie != null) 'Cookie': 'session_id=$cookie',
          },
        ),
      );
      _captureSessionCookie(r, cleanBase, database);
      return r;
    }

    return _safeRequest(() async {
      final cookie = await _ensureDbSessionCookie(cleanBase, database);
      var r = await execute(cookie);
      if (r.statusCode == 404) {
        final refreshed = await _ensureDbSessionCookie(
          cleanBase,
          database,
          forceRefresh: true,
        );
        r = await execute(refreshed);
      }
      return r;
    });
  }

  Future<ApiResponse> postOdoo({
    required String odooBaseUrl,
    required String database,
    required String accessToken,
    required String path,
    required Map<String, dynamic> data,
  }) async {
    final cleanBase = odooBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final encoded = jsonEncode(data);

    Future<Response<dynamic>> execute(String? cookie) async {
      final r = await _dio.post(
        '$cleanBase$path',
        queryParameters: {'db': database},
        data: encoded,
        options: Options(
          contentType: 'text/plain; charset=utf-8',
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $accessToken',
            'X-Odoo-Database': database,
            if (cookie != null) 'Cookie': 'session_id=$cookie',
          },
        ),
      );
      _captureSessionCookie(r, cleanBase, database);
      return r;
    }

    return _safeRequest(() async {
      final cookie = await _ensureDbSessionCookie(cleanBase, database);
      var r = await execute(cookie);
      if (r.statusCode == 404) {
        final refreshed = await _ensureDbSessionCookie(
          cleanBase,
          database,
          forceRefresh: true,
        );
        r = await execute(refreshed);
      }
      return r;
    });
  }

  Future<ApiResponse> _safeRequest(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      final status = response.statusCode ?? 500;
      dynamic body = response.data;
      if (body is String && body.trim().startsWith('{')) {
        try {
          body = jsonDecode(body);
        } catch (_) {}
      }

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
