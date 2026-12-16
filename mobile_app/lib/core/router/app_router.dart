import 'package:flutter/foundation.dart';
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
import '../../features/store_assistant/presentation/store_cart_screen.dart';
import '../../features/store_assistant/presentation/store_home_screen.dart';
import '../../features/store_assistant/presentation/store_order_ticket_screen.dart';
import '../../features/sync/presentation/outbox_screen.dart';
import '../../features/visits/presentation/visit_flow_screen.dart';
import '../database/app_database.dart';
import '../providers/app_providers.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<SessionState>(sessionControllerProvider, (prev, next) {
    final authChanged = prev?.isAuthenticated != next.isAuthenticated ||
        prev?.initialized != next.initialized ||
        prev?.user?.advisorMode != next.user?.advisorMode ||
        prev?.license?.modules.storeAssistant != next.license?.modules.storeAssistant;
    if (authChanged) {
      refreshNotifier.trigger();
    }
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      if (!session.initialized) return null;

      final loc = state.matchedLocation;
      final isAuth = session.isAuthenticated;

      if (!isAuth && loc != '/login') {
        return '/login';
      }
      final mods = session.license?.modules;
      final storeEnabled = mods?.storeAssistant == true;
      final isStoreOnly = storeEnabled && session.user?.advisorMode == 'store';
      final defaultHome = isStoreOnly ? '/store' : '/dashboard';

      if (isAuth && loc == '/login') {
        return defaultHome;
      }

      // Guardias estrictas por módulos contratados en la licencia
      if (isAuth && mods != null) {
        if (loc.startsWith('/store') && !storeEnabled) return '/dashboard';
        if (loc == '/dashboard' && isStoreOnly) return '/store';
        if (loc.startsWith('/catalog') && !mods.catalog) return defaultHome;
        if (loc == '/customers/create' && !mods.createCustomers) return '/customers';
        if (loc.startsWith('/customers') && !mods.customers) return defaultHome;
        if (loc.startsWith('/visit-flow') && !mods.visitsGps) return defaultHome;
        if (loc.startsWith('/routes') && !mods.routes) return defaultHome;
        if (loc.startsWith('/orders') && !mods.orders) return defaultHome;
        if (loc.startsWith('/payments') && !mods.paymentsPortfolio) return defaultHome;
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
      GoRoute(
        path: '/store',
        builder: (context, state) => const StoreHomeScreen(),
      ),
      GoRoute(
        path: '/store/cart/:uuid',
        builder: (context, state) {
          final uuid = state.pathParameters['uuid'] ?? '';
          return StoreCartScreen(cartUuid: uuid);
        },
      ),
      GoRoute(
        path: '/store/ticket',
        builder: (context, state) {
          final args = state.extra as StoreOrderTicketArgs;
          return StoreOrderTicketScreen(args: args);
        },
      ),
    ],
  );
});
