import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';

/// ─────────────────────────────────────────────
/// 🧭 ROUTER PROVIDER (Riverpod)
/// ─────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',

    /// ───────────────────────────────────────────
    /// 📍 ROUTES
    /// ───────────────────────────────────────────

    routes: [
      /// 🔐 Login
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      /// 📊 Dashboard
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
    ],

    /// ───────────────────────────────────────────
    /// 🔁 REDIRECTION LOGIC
    /// ───────────────────────────────────────────
    redirect: (context, state) {
      final isGoingToLogin = state.matchedLocation == '/login';

      /// 👉 ici plus tard tu mettras ton auth state (Riverpod)
      final isLoggedIn = false;

      /// ❌ pas connecté → force login
      if (!isLoggedIn && !isGoingToLogin) {
        return '/login';
      }

      /// ❌ connecté → évite retour login
      if (isLoggedIn && isGoingToLogin) {
        return '/dashboard';
      }

      return null;
    },
  );
});