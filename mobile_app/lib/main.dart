import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: SosComercialApp()));
}

class SosComercialApp extends ConsumerWidget {
  const SosComercialApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: session.activeBranding.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildLight(session.activeBranding),
      routerConfig: router,
    );
  }
}
