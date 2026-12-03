import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/sync/presentation/outbox_screen.dart';
import '../providers/app_providers.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionControllerProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      if (!session.initialized) return null;

      final loc = state.matchedLocation;
      final isAuth = session.isAuthenticated;

      if (!isAuth && loc != '/login') {
        return '/login';
      }
      if (isAuth && loc == '/login') {
        return '/dashboard';
      }

      // Guardias por módulos habilitados en la licencia
      final mods = session.license?.modules;
      if (isAuth && mods != null) {
        if (loc.startsWith('/catalog') && !mods.catalog) return '/dashboard';
        if (loc.startsWith('/customers') && !mods.customers) return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/sync',
        builder: (context, state) => const OutboxScreen(),
      ),
      GoRoute(
        path: '/catalog',
        builder: (context, state) => const _ModulePlaceholderScreen(
          title: 'Catálogo de Productos',
          phaseNote: 'Disponible en Fase 4.1 (Catálogo y Tarifas).',
        ),
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) => const _ModulePlaceholderScreen(
          title: 'Clientes y Visitas',
          phaseNote: 'Disponible en Fase 4.2 (Clientes, Visitas GPS, Pedidos y Recaudos).',
        ),
      ),
    ],
  );
});

class _ModulePlaceholderScreen extends StatelessWidget {
  final String title;
  final String phaseNote;

  const _ModulePlaceholderScreen({
    required this.title,
    required this.phaseNote,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(phaseNote, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
