import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/kitchen_display/presentation/kitchen_dashboard_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../shared/widgets/main_shell.dart';

abstract class AppRoutes {
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const orders = '/orders';
  static const settings = '/settings';
  static const profile = '/profile';
}

// Auth service provider for router
final authServiceForRouterProvider = Provider((ref) => AuthService());

// Router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  final authService = ref.watch(authServiceForRouterProvider);
  
  return GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) async {
      final isLoggedIn = await authService.isLoggedIn();
      final isLoginRoute = state.matchedLocation == AppRoutes.login;

      // Agar login qilgan bo'lsa va login sahifasida bo'lsa, dashboard ga yo'naltirish
      if (isLoggedIn && isLoginRoute) {
        return AppRoutes.dashboard;
      }

      // Agar login qilmagan bo'lsa va login sahifasida emas bo'lsa, login ga yo'naltirish
      if (!isLoggedIn && !isLoginRoute) {
        return AppRoutes.login;
      }

      return null; // Hech qanday redirect kerak emas
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const KitchenDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => const OrdersScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});

// Legacy support - eski kod uchun
final appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (context, state) => const KitchenDashboardScreen(),
        ),
        GoRoute(
          path: AppRoutes.orders,
          builder: (context, state) => const OrdersScreen(),
        ),
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
  ],
);
