class OdooConnectionConfig {
  final String baseUrl;
  final String database;
  final String version;

  const OdooConnectionConfig({
    required this.baseUrl,
    required this.database,
    required this.version,
  });

  factory OdooConnectionConfig.fromJson(Map<String, dynamic> json) {
    return OdooConnectionConfig(
      baseUrl: (json['base_url'] ?? '').toString().trim().replaceAll(RegExp(r'/+$'), ''),
      database: (json['database'] ?? '').toString().trim(),
      version: (json['version'] ?? '15.0').toString().trim(),
    );
  }

  Map<String, dynamic> toJson() => {
        'base_url': baseUrl,
        'database': database,
        'version': version,
      };
}

class ModuleFlags {
  final bool catalog;
  final bool pricelists;
  final bool customers;
  final bool createCustomers;
  final bool visitsGps;
  final bool visitPhotos;
  final bool routes;
  final bool orders;
  final bool paymentsPortfolio;
  final bool whatsappReceipts;
  final bool storeAssistant;

  const ModuleFlags({
    this.catalog = true,
    this.pricelists = false,
    this.customers = true,
    this.createCustomers = false,
    this.visitsGps = true,
    this.visitPhotos = false,
    this.routes = true,
    this.orders = true,
    this.paymentsPortfolio = false,
    this.whatsappReceipts = true,
    this.storeAssistant = false,
  });

  factory ModuleFlags.fromJson(Map<String, dynamic>? json) {
    final map = json ?? const {};
    return ModuleFlags(
      catalog: map['catalog'] == true,
      pricelists: map['pricelists'] == true,
      customers: map['customers'] == true,
      createCustomers: map['create_customers'] == true,
      visitsGps: map['visits_gps'] == true,
      visitPhotos: map['visit_photos'] == true,
      routes: map.containsKey('routes') ? map['routes'] == true : true,
      orders: map['orders'] == true,
      paymentsPortfolio: map['payments_portfolio'] == true,
      whatsappReceipts:
          map.containsKey('whatsapp_receipts') ? map['whatsapp_receipts'] == true : true,
      storeAssistant: map['store_assistant'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'catalog': catalog,
        'pricelists': pricelists,
        'customers': customers,
        'create_customers': createCustomers,
        'visits_gps': visitsGps,
        'visit_photos': visitPhotos,
        'routes': routes,
        'orders': orders,
        'payments_portfolio': paymentsPortfolio,
        'whatsapp_receipts': whatsappReceipts,
        'store_assistant': storeAssistant,
      };
}

class BrandingConfig {
  final String appTitle;
  final String primaryColorHex;
  final String secondaryColorHex;
  final String logoUrl;

  const BrandingConfig({
    this.appTitle = 'SOS Comercial',
    this.primaryColorHex = '#E17726',
    this.secondaryColorHex = '#51344D',
    this.logoUrl = '',
  });

  factory BrandingConfig.fromJson(Map<String, dynamic>? json) {
    final map = json ?? const {};
    return BrandingConfig(
      appTitle: (map['app_title'] ?? 'SOS Comercial').toString(),
      primaryColorHex: (map['primary_color'] ?? '#E17726').toString(),
      secondaryColorHex: (map['secondary_color'] ?? '#51344D').toString(),
      logoUrl: (map['logo_url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'app_title': appTitle,
        'primary_color': primaryColorHex,
        'secondary_color': secondaryColorHex,
        'logo_url': logoUrl,
      };
}

class AppUpdateInfo {
  final String versionName;
  final int buildNumber;
  final int minSupportedBuild;
  final bool forceUpdate;
  final String changelog;
  final String apkUrl;
  final int fileSize;
  final String sha256;

  const AppUpdateInfo({
    required this.versionName,
    required this.buildNumber,
    this.minSupportedBuild = 1,
    this.forceUpdate = false,
    this.changelog = '',
    required this.apkUrl,
    this.fileSize = 0,
    this.sha256 = '',
  });

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      versionName: (json['version_name'] ?? '').toString(),
      buildNumber: (json['build_number'] as num?)?.toInt() ?? 0,
      minSupportedBuild: (json['min_supported_build'] as num?)?.toInt() ?? 1,
      forceUpdate: json['force_update'] == true,
      changelog: (json['changelog'] ?? '').toString(),
      apkUrl: (json['apk_url'] ?? json['latest_url'] ?? '').toString(),
      fileSize: (json['file_size'] as num?)?.toInt() ?? 0,
      sha256: (json['sha256'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'version_name': versionName,
        'build_number': buildNumber,
        'min_supported_build': minSupportedBuild,
        'force_update': forceUpdate,
        'changelog': changelog,
        'apk_url': apkUrl,
        'file_size': fileSize,
        'sha256': sha256,
      };
}

class LicenseProfile {
  final String companyCode;
  final String companyName;
  final String status;
  final String planName;
  final String? expiresAt;
  final int offlineGraceDays;
  final int maxUsers;
  final OdooConnectionConfig odoo;
  final ModuleFlags modules;
  final BrandingConfig branding;
  final String licenseSignature;
  final String issuedAt;
  final AppUpdateInfo? appUpdate;

  const LicenseProfile({
    required this.companyCode,
    required this.companyName,
    required this.status,
    required this.planName,
    required this.expiresAt,
    required this.offlineGraceDays,
    required this.maxUsers,
    required this.odoo,
    required this.modules,
    required this.branding,
    required this.licenseSignature,
    required this.issuedAt,
    this.appUpdate,
  });

  factory LicenseProfile.fromJson(Map<String, dynamic> json) {
    return LicenseProfile(
      companyCode: (json['company_code'] ?? '').toString(),
      companyName: (json['company_name'] ?? '').toString(),
      status: (json['status'] ?? 'active').toString(),
      planName: (json['plan_name'] ?? 'Estándar').toString(),
      expiresAt: json['expires_at']?.toString(),
      offlineGraceDays: (json['offline_grace_days'] as num?)?.toInt() ?? 7,
      maxUsers: (json['max_users'] as num?)?.toInt() ?? 5,
      odoo: OdooConnectionConfig.fromJson(
        Map<String, dynamic>.from(json['odoo'] ?? const {}),
      ),
      modules: ModuleFlags.fromJson(
        json['modules'] is Map ? Map<String, dynamic>.from(json['modules']) : null,
      ),
      branding: BrandingConfig.fromJson(
        json['branding'] is Map ? Map<String, dynamic>.from(json['branding']) : null,
      ),
      licenseSignature: (json['license_signature'] ?? '').toString(),
      issuedAt: (json['issued_at'] ?? '').toString(),
      appUpdate: json['app_update'] is Map
          ? AppUpdateInfo.fromJson(Map<String, dynamic>.from(json['app_update']))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'company_code': companyCode,
        'company_name': companyName,
        'status': status,
        'plan_name': planName,
        'expires_at': expiresAt,
        'offline_grace_days': offlineGraceDays,
        'max_users': maxUsers,
        'odoo': odoo.toJson(),
        'modules': modules.toJson(),
        'branding': branding.toJson(),
        'license_signature': licenseSignature,
        'issued_at': issuedAt,
        if (appUpdate != null) 'app_update': appUpdate!.toJson(),
      };
}

class SessionUser {
  final int id;
  final String name;
  final String login;
  final int companyId;
  final String companyName;
  final String currencySymbol;
  final String currencyName;
  final String advisorMode; // 'field' | 'store' | 'hybrid'

  const SessionUser({
    required this.id,
    required this.name,
    required this.login,
    required this.companyId,
    required this.companyName,
    required this.currencySymbol,
    required this.currencyName,
    this.advisorMode = 'field',
  });

  factory SessionUser.fromJson(Map<String, dynamic> json) {
    return SessionUser(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      login: (json['login'] ?? '').toString(),
      companyId: (json['company_id'] as num?)?.toInt() ?? 1,
      companyName: (json['company_name'] ?? '').toString(),
      currencySymbol: (json['currency_symbol'] ?? '\$').toString(),
      currencyName: (json['currency_name'] ?? 'COP').toString(),
      advisorMode: (json['advisor_mode'] ?? 'field').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'login': login,
        'company_id': companyId,
        'company_name': companyName,
        'currency_symbol': currencySymbol,
        'currency_name': currencyName,
        'advisor_mode': advisorMode,
      };
}

class StorePolicyConfig {
  final int? defaultPartnerId;
  final String defaultPartnerName;
  final bool allowDiscount;
  final double maxDiscountPct;
  final bool showOtherWarehouses;

  const StorePolicyConfig({
    this.defaultPartnerId,
    this.defaultPartnerName = 'Consumidor Final',
    this.allowDiscount = false,
    this.maxDiscountPct = 10.0,
    this.showOtherWarehouses = true,
  });

  factory StorePolicyConfig.fromJson(Map<String, dynamic>? json) {
    final map = json ?? const {};
    return StorePolicyConfig(
      defaultPartnerId: (map['default_partner_id'] as num?)?.toInt(),
      defaultPartnerName: (map['default_partner_name'] ?? 'Consumidor Final').toString(),
      allowDiscount: map['allow_discount'] == true,
      maxDiscountPct: (map['max_discount_pct'] as num?)?.toDouble() ?? 10.0,
      showOtherWarehouses: map.containsKey('show_other_warehouses')
          ? map['show_other_warehouses'] == true
          : true,
    );
  }

  Map<String, dynamic> toJson() => {
        'default_partner_id': defaultPartnerId,
        'default_partner_name': defaultPartnerName,
        'allow_discount': allowDiscount,
        'max_discount_pct': maxDiscountPct,
        'show_other_warehouses': showOtherWarehouses,
      };
}

class AppPolicyConfig {
  final bool requireGpsCustomer;
  final bool requireGpsOrder;
  final bool requireGpsVisit;
  final bool requireSignatureOrder;
  final bool requireSignaturePayment;
  final bool requireSignatureVisit;
  final bool requirePhotoOrder;
  final bool requirePhotoPayment;
  final bool requirePhotoVisit;
  final StorePolicyConfig store;

  const AppPolicyConfig({
    this.requireGpsCustomer = false,
    this.requireGpsOrder = false,
    this.requireGpsVisit = true,
    this.requireSignatureOrder = false,
    this.requireSignaturePayment = false,
    this.requireSignatureVisit = false,
    this.requirePhotoOrder = false,
    this.requirePhotoPayment = false,
    this.requirePhotoVisit = false,
    this.store = const StorePolicyConfig(),
  });

  factory AppPolicyConfig.fromJson(Map<String, dynamic>? json) {
    final map = json ?? const {};
    return AppPolicyConfig(
      requireGpsCustomer: map['require_gps_customer'] == true,
      requireGpsOrder: map['require_gps_order'] == true,
      requireGpsVisit: map.containsKey('require_gps_visit')
          ? map['require_gps_visit'] == true
          : true,
      requireSignatureOrder: map['require_signature_order'] == true,
      requireSignaturePayment: map['require_signature_payment'] == true,
      requireSignatureVisit: map['require_signature_visit'] == true,
      requirePhotoOrder: map['require_photo_order'] == true,
      requirePhotoPayment: map['require_photo_payment'] == true,
      requirePhotoVisit: map['require_photo_visit'] == true,
      store: StorePolicyConfig.fromJson(
        map['store'] is Map ? Map<String, dynamic>.from(map['store']) : null,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'require_gps_customer': requireGpsCustomer,
        'require_gps_order': requireGpsOrder,
        'require_gps_visit': requireGpsVisit,
        'require_signature_order': requireSignatureOrder,
        'require_signature_payment': requireSignaturePayment,
        'require_signature_visit': requireSignatureVisit,
        'require_photo_order': requirePhotoOrder,
        'require_photo_payment': requirePhotoPayment,
        'require_photo_visit': requirePhotoVisit,
        'store': store.toJson(),
      };
}
