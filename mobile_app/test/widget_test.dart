import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sos_comercial/core/config/license_models.dart';
import 'package:sos_comercial/core/theme/app_theme.dart';

void main() {
  test('LicenseProfile parses bootstrap contract JSON cleanly', () {
    final profile = LicenseProfile.fromJson({
      'company_code': 'POLARIS-01',
      'company_name': 'Polaris S.A.S.',
      'status': 'active',
      'plan_name': 'Comercial Pro',
      'expires_at': '2027-12-31',
      'offline_grace_days': 7,
      'max_users': 10,
      'odoo': {
        'base_url': 'https://polaris.solucionesos.com/',
        'database': 'polaris',
        'version': '15.0',
      },
      'modules': {
        'catalog': true,
        'pricelists': true,
        'customers': true,
        'create_customers': false,
        'visits_gps': true,
        'visit_photos': true,
        'orders': true,
        'payments_portfolio': false,
      },
      'branding': {
        'app_title': 'SOS Comercial',
        'primary_color': '#E17726',
        'secondary_color': '#51344D',
        'logo_url': '',
      },
      'license_signature': 'sig123',
      'issued_at': '2026-12-03T15:00:00Z',
    });

    expect(profile.companyCode, 'POLARIS-01');
    expect(profile.odoo.baseUrl, 'https://polaris.solucionesos.com');
    expect(profile.odoo.version, '15.0');
    expect(profile.modules.catalog, isTrue);
    expect(profile.modules.paymentsPortfolio, isFalse);
    expect(
      AppTheme.parseHexColor(profile.branding.primaryColorHex, Colors.black),
      const Color(0xFFE17726),
    );
  });
}
