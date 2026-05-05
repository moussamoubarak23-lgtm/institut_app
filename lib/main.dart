import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart'; // généré par flutterfire configure

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

/// ─────────────────────────────────────────────
/// 🚀 ENTRY POINT
/// ─────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// 🔥 Firebase init
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: InstitutApp(),
    ),
  );
}

/// ─────────────────────────────────────────────
/// 🏗️ ROOT APP
/// ─────────────────────────────────────────────

class InstitutApp extends ConsumerWidget {
  const InstitutApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Institut Manager',

      /// 🎨 Theme
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,

      /// 🚫 Debug banner
      debugShowCheckedModeBanner: false,

      /// 🧭 Router (go_router)
      routerConfig: router,
    );
  }
}