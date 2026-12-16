import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../config/license_models.dart';

class SecureStorageService {
  static const _kLicenseServerUrl = 'sos_license_server_url';
  static const _kLicenseProfile = 'sos_license_profile';
  static const _kAccessToken = 'sos_access_token';
  static const _kSessionUser = 'sos_session_user';
  static const _kAppPolicyConfig = 'sos_app_policy_config';
  static const _kDeviceId = 'sos_device_id';

  static const defaultLicenseServerUrl = 'https://cloud.solucionesos.com';

  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  Future<String> getOrCreateDeviceId() async {
    final existing = await _storage.read(key: _kDeviceId);
    if (existing != null && existing.isNotEmpty) return existing;
    final generated = const Uuid().v4();
    await _storage.write(key: _kDeviceId, value: generated);
    return generated;
  }

  Future<String> getLicenseServerUrl() async {
    final url = await _storage.read(key: _kLicenseServerUrl);
    if (url == null || url.trim().isEmpty) return defaultLicenseServerUrl;
    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  Future<void> saveLicenseServerUrl(String url) async {
    await _storage.write(
      key: _kLicenseServerUrl,
      value: url.trim().replaceAll(RegExp(r'/+$'), ''),
    );
  }

  Future<void> saveLicenseProfile(LicenseProfile profile) async {
    await _storage.write(
      key: _kLicenseProfile,
      value: jsonEncode(profile.toJson()),
    );
  }

  Future<LicenseProfile?> readLicenseProfile() async {
    final raw = await _storage.read(key: _kLicenseProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      return LicenseProfile.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSession({
    required String accessToken,
    required SessionUser user,
  }) async {
    await _storage.write(key: _kAccessToken, value: accessToken);
    await _storage.write(key: _kSessionUser, value: jsonEncode(user.toJson()));
  }

  Future<String?> readAccessToken() => _storage.read(key: _kAccessToken);

  Future<SessionUser?> readSessionUser() async {
    final raw = await _storage.read(key: _kSessionUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return SessionUser.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveAppPolicyConfig(AppPolicyConfig config) async {
    await _storage.write(
      key: _kAppPolicyConfig,
      value: jsonEncode(config.toJson()),
    );
  }

  Future<AppPolicyConfig> readAppPolicyConfig() async {
    final raw = await _storage.read(key: _kAppPolicyConfig);
    if (raw == null || raw.isEmpty) return const AppPolicyConfig();
    try {
      return AppPolicyConfig.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return const AppPolicyConfig();
    }
  }

  Future<void> clearAuthSession() async {
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kSessionUser);
    await _storage.delete(key: _kAppPolicyConfig);
  }

  Future<void> clearAll() async {
    await _storage.delete(key: _kLicenseProfile);
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kSessionUser);
    await _storage.delete(key: _kAppPolicyConfig);
  }
}
