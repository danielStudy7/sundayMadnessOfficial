import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/app/router/app_router.dart';
import 'package:sunday_madness_official/core/config/app_config.dart';
import 'package:sunday_madness_official/core/theme/app_theme.dart';

class SundayMadnessApp extends ConsumerWidget {
  const SundayMadnessApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = AppConfig.instance;
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: config.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: !config.environment.isProduction,
    );
  }
}
