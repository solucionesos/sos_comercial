import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/catalog/presentation/catalog_screen.dart';
import '../../features/customers/presentation/create_customer_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/orders/presentation/order_history_screen.dart';
import '../../features/orders/presentation/order_screen.dart';
import '../../features/payments/presentation/payment_screen.dart';
import '../../features/routes/presentation/route_screen.dart';
import '../../features/sync/presentation/outbox_screen.dart';
import '../../features/visits/presentation/visit_flow_screen.dart';
import '../database/app_database.dart';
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

      // Guardias estrictas por módulos contratados en la licencia
      final mods = session.license?.modules;
      if (isAuth && mods != null) {
        if (loc.startsWith('/catalog') && !mods.catalog) return '/dashboard';
        if (loc == '/customers/create' && !mods.createCustomers) return '/customers';
        if (loc.startsWith('/customers') && !mods.customers) return '/dashboard';
        if (loc.startsWith('/visit-flow') && !mods.visitsGps) return '/dashboard';
        if (loc.startsWith('/routes') && !mods.routes) return '/dashboard';
        if (loc.startsWith('/orders') && !mods.orders) return '/dashboard';
        if (loc.startsWith('/payments') && !mods.paymentsPortfolio) return '/dashboard';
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
        builder: (context, state) => const CatalogScreen(),
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) => const CustomersScreen(),
      ),
      GoRoute(
        path: '/customers/create',
        builder: (context, state) => const CreateCustomerScreen(),
      ),
      GoRoute(
        path: '/routes',
        builder: (context, state) => const RouteScreen(),
      ),
      GoRoute(
        path: '/visit-flow',
        builder: (context, state) {
          final customer = state.extra as Customer;
          return VisitFlowScreen(customer: customer);
        },
      ),
      GoRoute(
        path: '/customers/orders',
        builder: (context, state) {
          final customer = state.extra as Customer;
          return OrderHistoryScreen(customer: customer);
        },
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) {
          if (state.extra is OrderScreenArgs) {
            final args = state.extra as OrderScreenArgs;
            return OrderScreen(
              customer: args.customer,
              prefillLines: args.prefillLines,
            );
          }
          final customer = state.extra as Customer;
          return OrderScreen(customer: customer);
        },
      ),
      GoRoute(
        path: '/payments',
        builder: (context, state) {
          final customer = state.extra as Customer;
          return PaymentScreen(customer: customer);
        },
      ),
    ],
  );
});
