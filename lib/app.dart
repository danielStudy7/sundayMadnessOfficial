import "package:flutter/material.dart";
import "package:sunday_madness_official/core/config/app_config.dart";
import "package:sunday_madness_official/core/theme/app_theme.dart";
import "package:sunday_madness_official/router/app_router.dart";

class SundayMadnessApp extends StatelessWidget {
  const SundayMadnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.instance;

    return MaterialApp.router(
      title: config.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: !config.environment.isProduction,
    );
  }
}
