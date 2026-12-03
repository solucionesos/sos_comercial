import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _companyFormKey = GlobalKey<FormState>();
  final _loginFormKey = GlobalKey<FormState>();

  final _companyCodeCtrl = TextEditingController();
  final _licenseServerCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _showServerConfig = false;
  bool _obscurePass = true;

  @override
  void initState() {
    super.initState();
    final currentUrl = ref.read(sessionControllerProvider).licenseServerUrl;
    _licenseServerCtrl.text = currentUrl;
  }

  @override
  void dispose() {
    _companyCodeCtrl.dispose();
    _licenseServerCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitCompany() async {
    if (!(_companyFormKey.currentState?.validate() ?? false)) return;
    await ref.read(sessionControllerProvider.notifier).resolveCompanyCode(
          companyCode: _companyCodeCtrl.text.trim(),
          customLicenseServerUrl: _licenseServerCtrl.text.trim(),
        );
  }

  Future<void> _submitLogin() async {
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;
    await ref.read(sessionControllerProvider.notifier).loginOdoo(
          login: _userCtrl.text.trim(),
          password: _passCtrl.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final colors = Theme.of(context).colorScheme;
    final license = session.license;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colors.secondary, colors.secondary.withOpacity(0.88)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border(
                        bottom: BorderSide(color: colors.primary, width: 4),
                      ),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.storefront_rounded, size: 34, color: colors.primary),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          session.activeBranding.appTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          license == null
                              ? 'Soluciones Open Source • Fuerza Comercial'
                              : '${license.companyName} • ${license.planName}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  if (session.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              session.errorMessage!,
                              style: TextStyle(color: Colors.red.shade800, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (license == null)
                    _buildStepCompany(session, colors)
                  else
                    _buildStepCredentials(session, colors),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepCompany(SessionState session, ColorScheme colors) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _companyFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Paso 1 · Identifica tu Empresa',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Ingresa el código asignado por Soluciones Open Source para cargar tu plan y conexión Odoo.',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _companyCodeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Código de Empresa',
                  hintText: 'Ej: POLARIS-01',
                  prefixIcon: Icon(Icons.business_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 3) {
                    return 'Ingrese un código de empresa válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => setState(() => _showServerConfig = !_showServerConfig),
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(_showServerConfig ? 'Ocultar servidor' : 'Servidor de licencias'),
                ),
              ),
              if (_showServerConfig) ...[
                TextFormField(
                  controller: _licenseServerCtrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL Servidor Central',
                    hintText: 'https://cloud.solucionesos.com',
                    prefixIcon: Icon(Icons.cloud_outlined),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: session.isLoading ? null : _submitCompany,
                child: session.isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text('Continuar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepCredentials(SessionState session, ColorScheme colors) {
    final license = session.license!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _loginFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Paso 2 · Iniciar Sesión',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Chip(
                    label: Text('Odoo ${license.odoo.version}', style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Empresa: ${license.companyCode} (${license.odoo.database})',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _userCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Usuario / Correo Odoo',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingrese su usuario' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passCtrl,
                obscureText: _obscurePass,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Ingrese su contraseña' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: session.isLoading ? null : _submitLogin,
                child: session.isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text('Ingresar'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: session.isLoading
                    ? null
                    : () => ref.read(sessionControllerProvider.notifier).switchCompany(),
                child: const Text('Cambiar código de empresa'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
