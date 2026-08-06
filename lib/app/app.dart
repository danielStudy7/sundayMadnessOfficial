import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/core/env.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/core/theme.dart';

class SundayMadnessApp extends ConsumerWidget {
  const SundayMadnessApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = Env.instance;
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: config.appName,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      debugShowCheckedModeBanner: !config.environment.isProduction,
    );
  }
}
