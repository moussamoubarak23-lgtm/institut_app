import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../shared/widgets/main_shell.dart';
import '../api/api_client.dart';

/// ---------------------------------------------------------------------------
/// Placeholder Screen
/// À remplacer plus tard par les vraies pages.
/// ---------------------------------------------------------------------------
class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(
          title,
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Router Provider
/// ---------------------------------------------------------------------------
final routerProvider = Provider<GoRouter>((ref) {
  const storage = FlutterSecureStorage();

  return GoRouter(
    initialLocation: AppRoutes.dashboard,

    /// -----------------------------------------------------------------------
    /// Global Auth Guard
    /// Vérifie le token à chaque navigation
    /// -----------------------------------------------------------------------
    redirect: (context, state) async {
      final token = await storage.read(key: kAccessTokenKey);

      final isLoginPage =
          state.matchedLocation == AppRoutes.login;

      // Pas connecté → login
      if (token == null && !isLoginPage) {
        return AppRoutes.login;
      }

      // Déjà connecté → dashboard
      if (token != null && isLoginPage) {
        return AppRoutes.dashboard;
      }

      return null;
    },

    routes: [
      /// ---------------------------------------------------------------------
      /// Login
      /// ---------------------------------------------------------------------
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),

      /// ---------------------------------------------------------------------
      /// Main Shell
      /// ---------------------------------------------------------------------
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),

          GoRoute(
            path: AppRoutes.students,
            builder: (_, __) => const PlaceholderScreen(
              title: 'Étudiants',
            ),
          ),

          GoRoute(
            path: AppRoutes.teachers,
            builder: (_, __) => const PlaceholderScreen(
              title: 'Enseignants',
            ),
          ),

          GoRoute(
            path: AppRoutes.payments,
            builder: (_, __) => const PlaceholderScreen(
              title: 'Paiements',
            ),
          ),

          GoRoute(
            path: AppRoutes.courses,
            builder: (_, __) => const PlaceholderScreen(
              title: 'Cours',
            ),
          ),
        ],
      ),
    ],
  );
});

/// ---------------------------------------------------------------------------
/// App Routes
/// Centralisation des routes
/// ---------------------------------------------------------------------------
abstract class AppRoutes {
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const students = '/students';
  static const teachers = '/teachers';
  static const payments = '/payments';
  static const courses = '/courses';
}