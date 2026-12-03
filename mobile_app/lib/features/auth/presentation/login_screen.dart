import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_client.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _serverUrlController = TextEditingController(text: 'http://192.168.31.131:6015');
  final _dbController = TextEditingController();
  bool _isLoading = false;
  bool _showSettings = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _serverUrlController.text = prefs.getString('server_url') ?? 'http://192.168.31.131:6015';
      _dbController.text = prefs.getString('odoo_db') ?? '';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_url', _serverUrlController.text.trim());
    await prefs.setString('odoo_db', _dbController.text.trim());
  }

  Future<void> _doLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await _saveSettings();

    try {
      final apiClient = GetIt.instance<ApiClient>();
      // ApiClient.post() ahora retorna Map<String, dynamic> directamente
      final result = await apiClient.post(
        '/web/session/authenticate',
        data: {
          'jsonrpc': '2.0',
          'method': 'call',
          'params': {
            'db': _dbController.text.trim(),
            'login': _emailController.text.trim(),
            'password': _passwordController.text,
          },
        },
      );

      // Odoo devuelve el resultado en result['result']
      if (result['uid'] != null && result['uid'] != false) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_uid', result['uid'] as int);
        await prefs.setString('user_name', result['name'] ?? '');
        
        final sessionId = result['session_id'] as String?;
        if (sessionId != null && sessionId.isNotEmpty) {
          await prefs.setString('session_id', sessionId);
        }

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } else {
        setState(() {
          _errorMessage = 'Usuario o contraseña incorrectos. Verifique también la base de datos.';
        });
      }
    } on Exception catch (e) {
      String msg = e.toString();
      if (msg.contains('SocketException') || msg.contains('Connection refused')) {
        msg = 'No se pudo conectar con el servidor. Verifique la URL y que Odoo esté corriendo.';
      } else if (msg.contains('TimeoutException') || msg.contains('timeout')) {
        msg = 'Tiempo de espera agotado. Verifique la red y la dirección del servidor.';
      }
      setState(() {
        _errorMessage = msg;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _serverUrlController.dispose();
    _dbController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: primary),
            tooltip: 'Configurar servidor',
            onPressed: () => setState(() => _showSettings = !_showSettings),
          )
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.storefront, size: 80, color: primary),
                  const SizedBox(height: 16),
                  Text(
                    'Soluciones Open Source',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF262626),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Fuerza de Ventas Odoo',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Sección de configuración del servidor (desplegable)
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    crossFadeState: _showSettings
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: primary.withOpacity(0.4)),
                            borderRadius: BorderRadius.circular(8),
                            color: primary.withOpacity(0.05),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Configuración del Servidor',
                                  style: TextStyle(color: primary, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _serverUrlController,
                                decoration: const InputDecoration(
                                  labelText: 'URL del Servidor Odoo',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.cloud),
                                  hintText: 'http://192.168.31.131:6015',
                                ),
                                keyboardType: TextInputType.url,
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Ingrese la URL del servidor';
                                  if (!v.startsWith('http')) return 'La URL debe comenzar con http:// o https://';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _dbController,
                                decoration: const InputDecoration(
                                  labelText: 'Nombre de Base de Datos',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.storage),
                                  hintText: 'nombre_de_tu_base',
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Ingrese el nombre de la BD de Odoo';
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    secondChild: const SizedBox(height: 0),
                  ),

                  // Campo Usuario
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Usuario / Correo',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) => (v == null || v.isEmpty) ? 'Ingrese su usuario' : null,
                  ),
                  const SizedBox(height: 16),

                  // Campo Contraseña
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    obscureText: _obscurePassword,
                    validator: (v) => (v == null || v.isEmpty) ? 'Ingrese su contraseña' : null,
                  ),
                  const SizedBox(height: 16),

                  // Mensaje de error
                  if (_errorMessage != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Botón de Login
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 2,
                      ),
                      onPressed: _isLoading ? null : _doLogin,
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Text(
                              'Iniciar Sesión',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Toque el ícono ⚙️ para configurar el servidor',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
