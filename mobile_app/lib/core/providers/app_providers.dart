import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/license_models.dart';
import '../database/app_database.dart';
import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';
import '../sync/outbox_sync_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final outboxSyncServiceProvider = Provider<OutboxSyncService>((ref) {
  return OutboxSyncService(
    ref.watch(appDatabaseProvider),
    ref.watch(apiClientProvider),
  );
});

final pendingOutboxCountProvider = StreamProvider<int>((ref) {
  return ref.watch(appDatabaseProvider).watchPendingOutboxCount();
});

final outboxItemsProvider = StreamProvider<List<OutboxQueueData>>((ref) {
  return ref.watch(appDatabaseProvider).watchOutboxItems();
});

class SessionState {
  final bool initialized;
  final bool isLoading;
  final String licenseServerUrl;
  final LicenseProfile? license;
  final String? accessToken;
  final SessionUser? user;
  final AppPolicyConfig appPolicy;
  final String? errorMessage;

  const SessionState({
    this.initialized = false,
    this.isLoading = false,
    this.licenseServerUrl = SecureStorageService.defaultLicenseServerUrl,
    this.license,
    this.accessToken,
    this.user,
    this.appPolicy = const AppPolicyConfig(),
    this.errorMessage,
  });

  bool get isAuthenticated =>
      license != null &&
      accessToken != null &&
      accessToken!.isNotEmpty &&
      user != null;

  BrandingConfig get activeBranding =>
      license?.branding ?? const BrandingConfig();

  SessionState copyWith({
    bool? initialized,
    bool? isLoading,
    String? licenseServerUrl,
    LicenseProfile? license,
    bool clearLicense = false,
    String? accessToken,
    bool clearAuth = false,
    SessionUser? user,
    AppPolicyConfig? appPolicy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SessionState(
      initialized: initialized ?? this.initialized,
      isLoading: isLoading ?? this.isLoading,
      licenseServerUrl: licenseServerUrl ?? this.licenseServerUrl,
      license: clearLicense ? null : (license ?? this.license),
      accessToken: clearAuth ? null : (accessToken ?? this.accessToken),
      user: clearAuth ? null : (user ?? this.user),
      appPolicy: clearAuth ? const AppPolicyConfig() : (appPolicy ?? this.appPolicy),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SessionController extends StateNotifier<SessionState> {
  final SecureStorageService _storage;
  final ApiClient _api;
  final AppDatabase _db;
  final OutboxSyncService _sync;

  SessionController(this._storage, this._api, this._db, this._sync)
      : super(const SessionState()) {
    restore();
  }

  Future<void> restore() async {
    final serverUrl = await _storage.getLicenseServerUrl();
    final license = await _storage.readLicenseProfile();
    final token = await _storage.readAccessToken();
    final user = await _storage.readSessionUser();
    final policy = await _storage.readAppPolicyConfig();

    state = state.copyWith(
      initialized: true,
      licenseServerUrl: serverUrl,
      license: license,
      accessToken: token,
      user: user,
      appPolicy: policy,
      clearError: true,
    );
  }

  Future<void> refreshAppPolicy() async {
    final lic = state.license;
    final token = state.accessToken;
    if (lic == null || token == null || token.isEmpty) return;
    try {
      final resp = await _api.getOdoo(
        odooBaseUrl: lic.odoo.baseUrl,
        database: lic.odoo.database,
        accessToken: token,
        path: '/api/v2/sos-comercial/auth/me',
      );
      if (resp.data is Map) {
        final data = Map<String, dynamic>.from(resp.data as Map);
        AppPolicyConfig? updatedPolicy;
        SessionUser? updatedUser;
        if (data['app_config'] is Map) {
          updatedPolicy = AppPolicyConfig.fromJson(
            Map<String, dynamic>.from(data['app_config'] as Map),
          );
          await _storage.saveAppPolicyConfig(updatedPolicy);
        }
        if (data['user'] is Map) {
          updatedUser = SessionUser.fromJson(
            Map<String, dynamic>.from(data['user'] as Map),
          );
          await _storage.saveSession(accessToken: token, user: updatedUser);
        }
        if (updatedPolicy != null || updatedUser != null) {
          final policyChanged = updatedPolicy != null &&
              updatedPolicy.toJson().toString() != state.appPolicy.toJson().toString();
          final userChanged = updatedUser != null &&
              (state.user == null ||
                  updatedUser.toJson().toString() != state.user!.toJson().toString());
          if (policyChanged || userChanged) {
            state = state.copyWith(
              appPolicy: updatedPolicy ?? state.appPolicy,
              user: updatedUser ?? state.user,
            );
          }
        }
      }
    } catch (_) {
      // Modo offline: conserva la última política guardada
    }
  }

  Future<bool> resolveCompanyCode({
    required String companyCode,
    String? customLicenseServerUrl,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final serverUrl = (customLicenseServerUrl != null &&
              customLicenseServerUrl.trim().isNotEmpty)
          ? customLicenseServerUrl.trim()
          : state.licenseServerUrl;

      await _storage.saveLicenseServerUrl(serverUrl);
      final deviceId = await _storage.getOrCreateDeviceId();

      final profile = await _api.bootstrapLicense(
        licenseServerUrl: serverUrl,
        companyCode: companyCode,
        deviceId: deviceId,
      );
      await _storage.saveLicenseProfile(profile);

      state = state.copyWith(
        isLoading: false,
        licenseServerUrl: serverUrl,
        license: profile,
        clearAuth: true,
        clearError: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> loginOdoo({
    required String login,
    required String password,
  }) async {
    final license = state.license;
    if (license == null) {
      state = state.copyWith(errorMessage: 'Primero valide el código de empresa.');
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final deviceId = await _storage.getOrCreateDeviceId();
      final result = await _api.loginOdoo(
        odooBaseUrl: license.odoo.baseUrl,
        database: license.odoo.database,
        login: login,
        password: password,
        deviceId: deviceId,
      );

      await _storage.saveSession(
        accessToken: result.accessToken,
        user: result.user,
      );
      await _storage.saveAppPolicyConfig(result.appPolicy);

      state = state.copyWith(
        isLoading: false,
        accessToken: result.accessToken,
        user: result.user,
        appPolicy: result.appPolicy,
        clearError: true,
      );

      // Disparar primera sincronización en segundo plano sin bloquear la entrada
      _sync.pullMasters(
        license: license,
        accessToken: result.accessToken,
        forceFull: true,
      ).catchError((_) => <String, int>{});

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<void> switchCompany() async {
    await _storage.clearAll();
    await _db.clearAllBusinessData();
    state = state.copyWith(
      clearLicense: true,
      clearAuth: true,
      clearError: true,
    );
  }

  Future<void> logout() async {
    final lic = state.license;
    final token = state.accessToken;
    if (lic != null && token != null && token.isNotEmpty) {
      try {
        await _api.postOdoo(
          odooBaseUrl: lic.odoo.baseUrl,
          database: lic.odoo.database,
          accessToken: token,
          path: '/api/v2/sos-comercial/auth/logout',
          data: const {},
        );
      } catch (_) {}
    }
    await _storage.clearAuthSession();
    state = state.copyWith(clearAuth: true, clearError: true);
  }
}

final sessionControllerProvider =
    StateNotifierProvider<SessionController, SessionState>((ref) {
  return SessionController(
    ref.watch(secureStorageProvider),
    ref.watch(apiClientProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(outboxSyncServiceProvider),
  );
});
