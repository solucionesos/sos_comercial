import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ApiClient {
  late Dio _dio;

  ApiClient() {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.plain,
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final sessionId = prefs.getString('session_id');
        if (sessionId != null && sessionId.isNotEmpty) {
          options.headers['Cookie'] = 'session_id=$sessionId';
        }
        options.headers['Content-Type'] = 'application/json';
        options.headers['Accept'] = 'application/json';
        return handler.next(options);
      },
      onResponse: (response, handler) async {
        final setCookie = response.headers.map['set-cookie'];
        if (setCookie != null && setCookie.isNotEmpty) {
          for (var cookie in setCookie) {
            if (cookie.contains('session_id=')) {
              final parts = cookie.split('session_id=');
              if (parts.length > 1) {
                final sessionId = parts[1].split(';')[0].trim();
                if (sessionId.isNotEmpty) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('session_id', sessionId);
                }
              }
            }
          }
        }
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        return handler.next(e);
      },
    ));
  }

  Future<String> _getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('server_url') ?? 'http://192.168.31.131:6015';
  }

  /// Realiza un POST envolviendo la petición en un sobre JSON-RPC y desenvolviendo el resultado
  Future<Map<String, dynamic>> post(String path, {dynamic data}) async {
    final baseUrl = await _getBaseUrl();
    
    // Preparar el sobre JSON-RPC obligatorio para Odoo
    dynamic wrappedData = data;
    if (data is Map && !data.containsKey('jsonrpc')) {
      wrappedData = {
        'jsonrpc': '2.0',
        'method': 'call',
        'params': data,
      };
    } else if (data == null) {
      wrappedData = {
        'jsonrpc': '2.0',
        'method': 'call',
        'params': {},
      };
    }

    final response = await _dio.post(
      '$baseUrl$path',
      data: jsonEncode(wrappedData),
    );

    final body = response.data as String;
    final Map<String, dynamic> parsed = jsonDecode(body) as Map<String, dynamic>;

    if (parsed.containsKey('error')) {
      final errorData = parsed['error'];
      final message = errorData['data']?['message'] ?? errorData['message'] ?? 'Error desconocido';
      throw Exception(message);
    }

    if (parsed.containsKey('result')) {
      return parsed['result'] as Map<String, dynamic>;
    }

    return parsed;
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? queryParameters}) async {
    final baseUrl = await _getBaseUrl();
    final response = await _dio.get('$baseUrl$path', queryParameters: queryParameters);
    final body = response.data as String;
    final Map<String, dynamic> parsed = jsonDecode(body) as Map<String, dynamic>;

    if (parsed.containsKey('result')) {
      return parsed['result'] as Map<String, dynamic>;
    }
    return parsed;
  }
}
