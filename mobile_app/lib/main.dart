import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/config/feature_toggle_service.dart';
import 'core/theme/theme_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Generaré las vistas a continuación
import 'features/auth/presentation/login_screen.dart';
import 'features/catalog/infrastructure/catalog_repository_impl.dart';
import 'features/catalog/presentation/catalog_cubit.dart';
import 'features/catalog/presentation/catalog_screen.dart';
import 'features/customers/infrastructure/customer_repository_impl.dart';
import 'features/customers/presentation/customers_cubit.dart';
import 'features/customers/presentation/customers_screen.dart';
import 'features/visits/presentation/visit_screen.dart';
import 'features/orders/presentation/order_screen.dart';
import 'features/payments/presentation/payment_screen.dart';
import 'features/visits/presentation/visit_flow_screen.dart';
import 'features/visits/infrastructure/visit_repository_impl.dart';
import 'features/orders/infrastructure/order_repository_impl.dart';
import 'features/payments/infrastructure/payment_repository_impl.dart';
import 'core/network/api_client.dart';
import 'core/database/hive_setup.dart';
import 'core/network/sync_cubit.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerSingleton<FeatureToggleService>(FeatureToggleService());
  getIt.registerSingleton<ApiClient>(ApiClient());
  
  getIt.registerLazySingleton<CatalogRepositoryImpl>(
    () => CatalogRepositoryImpl(getIt<ApiClient>(), HiveSetup.catalogBox)
  );
  
  getIt.registerLazySingleton<CustomerRepositoryImpl>(
    () => CustomerRepositoryImpl(getIt<ApiClient>(), HiveSetup.customersBox)
  );
  
  getIt.registerLazySingleton<VisitRepositoryImpl>(
    () => VisitRepositoryImpl(getIt<ApiClient>(), HiveSetup.offlineVisitsBox)
  );

  getIt.registerLazySingleton<OrderRepositoryImpl>(
    () => OrderRepositoryImpl(getIt<ApiClient>(), HiveSetup.offlineOrdersBox)
  );

  getIt.registerLazySingleton<PaymentRepositoryImpl>(
    () => PaymentRepositoryImpl(getIt<ApiClient>(), HiveSetup.offlinePaymentsBox)
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveSetup.init();
  setupLocator();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
        BlocProvider<CatalogCubit>(create: (_) => CatalogCubit(getIt<CatalogRepositoryImpl>())),
        BlocProvider<CustomersCubit>(create: (_) => CustomersCubit(getIt<CustomerRepositoryImpl>())),
        BlocProvider<SyncCubit>(
          create: (_) => SyncCubit(
            getIt<VisitRepositoryImpl>(),
            getIt<OrderRepositoryImpl>(),
            getIt<PaymentRepositoryImpl>()
          )
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Tema Claro Corporativo
  ThemeData get _lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: const Color(0xFFFF9016),
      scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFF9016),
        foregroundColor: Colors.white,
      ),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFFF9016),
        secondary: Color(0xFF262626),
      ),
      useMaterial3: true,
    );
  }

  // Tema Oscuro Corporativo
  ThemeData get _darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFFFF9016),
      scaffoldBackgroundColor: const Color(0xFF1B1B1B),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF262626),
        foregroundColor: Color(0xFFFF9016),
      ),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFFF9016),
        secondary: Color(0xFFEAEAEA),
        surface: Color(0xFF262626),
      ),
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return MaterialApp(
          title: 'Soluciones OS Sales',
          theme: _lightTheme,
          darkTheme: _darkTheme,
          themeMode: themeState.themeMode,
          // Intercepta el escalado de texto en toda la app
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(themeState.textScaleFactor),
              ),
              child: child!,
            );
          },
          initialRoute: '/',
          routes: {
            '/': (context) => const LoginScreen(),
            '/dashboard': (context) => const MainDashboardScreen(),
            '/catalog': (context) => const CatalogScreen(),
            '/customers': (context) => const CustomersScreen(),
            '/visits': (context) => const VisitScreen(),
            '/orders': (context) => const OrderScreen(),
            '/payments': (context) => const PaymentScreen(),
            '/visit_flow': (context) => const VisitFlowScreen(),
          },
        );
      },
    );
  }
}

class MainDashboardScreen extends StatelessWidget {
  const MainDashboardScreen({super.key});

  void _showAccessibilityMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, state) {
            return Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Accesibilidad Visual', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Divider(),
                  const Text('Modo de Tema', style: TextStyle(fontWeight: FontWeight.bold)),
                  ListTile(
                    title: const Text('Sistema'),
                    leading: Radio<ThemeMode>(
                      value: ThemeMode.system,
                      groupValue: state.themeMode,
                      onChanged: (val) => context.read<ThemeCubit>().updateThemeMode(val!),
                      activeColor: const Color(0xFFFF9016),
                    ),
                  ),
                  ListTile(
                    title: const Text('Claro'),
                    leading: Radio<ThemeMode>(
                      value: ThemeMode.light,
                      groupValue: state.themeMode,
                      onChanged: (val) => context.read<ThemeCubit>().updateThemeMode(val!),
                      activeColor: const Color(0xFFFF9016),
                    ),
                  ),
                  ListTile(
                    title: const Text('Oscuro'),
                    leading: Radio<ThemeMode>(
                      value: ThemeMode.dark,
                      groupValue: state.themeMode,
                      onChanged: (val) => context.read<ThemeCubit>().updateThemeMode(val!),
                      activeColor: const Color(0xFFFF9016),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Tamaño de Texto', style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: state.textScaleFactor,
                    min: 0.8,
                    max: 2.0,
                    divisions: 6,
                    label: state.textScaleFactor.toStringAsFixed(1),
                    activeColor: const Color(0xFFFF9016),
                    onChanged: (val) => context.read<ThemeCubit>().updateTextScaleFactor(val),
                  ),
                  const SizedBox(height: 16),
                  const Text('Descarga de Datos', style: TextStyle(fontWeight: FontWeight.bold)),
                  FutureBuilder<SharedPreferences>(
                    future: SharedPreferences.getInstance(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();
                      final prefs = snapshot.data!;
                      bool downloadImages = prefs.getBool('download_images') ?? false;
                      
                      return StatefulBuilder(
                        builder: (context, setState) {
                          return SwitchListTile(
                            title: const Text('Descargar Imágenes del Catálogo'),
                            subtitle: const Text('Desactívelo para ahorrar datos móviles.'),
                            value: downloadImages,
                            activeColor: const Color(0xFFFF9016),
                            onChanged: (val) {
                              prefs.setBool('download_images', val);
                              setState(() => downloadImages = val);
                            },
                          );
                        }
                      );
                    }
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final featureToggle = getIt<FeatureToggleService>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soluciones OS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.accessibility_new),
            tooltip: 'Accesibilidad',
            onPressed: () => _showAccessibilityMenu(context),
          ),
        ],
      ),
      body: ListView(
        children: [
          if (featureToggle.isFeatureEnabled('catalog'))
            ListTile(
              title: const Text('Catálogo de Productos', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Ver precios e inventario'),
              leading: const CircleAvatar(backgroundColor: Color(0xFFFF9016), child: Icon(Icons.inventory, color: Colors.white)),
              onTap: () => Navigator.pushNamed(context, '/catalog'), 
            ),
          if (featureToggle.isFeatureEnabled('customers'))
            ListTile(
              title: const Text('Gestión de Clientes', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Cartera y datos'),
              leading: const CircleAvatar(backgroundColor: Color(0xFFFF9016), child: Icon(Icons.people, color: Colors.white)),
              onTap: () => Navigator.pushNamed(context, '/customers'), 
            ),

          const Divider(),
          ListTile(
            title: const Text('Cerrar Sesión'),
            leading: const Icon(Icons.logout, color: Colors.red),
            onTap: () => Navigator.pushReplacementNamed(context, '/'), 
          ),
        ],
      ),
      floatingActionButton: BlocConsumer<SyncCubit, SyncState>(
        listener: (context, state) {
          if (state is SyncSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sincronización Completada!'), backgroundColor: Colors.green));
          } else if (state is SyncError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${state.message}'), backgroundColor: Colors.red));
          }
        },
        builder: (context, state) {
          return FloatingActionButton.extended(
            onPressed: state is SyncInProgress ? null : () => context.read<SyncCubit>().syncAllOfflineData(),
            label: const Text('Sincronizar'),
            icon: state is SyncInProgress 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white)) 
                : const Icon(Icons.sync),
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          );
        },
      ),
    );
  }
}
