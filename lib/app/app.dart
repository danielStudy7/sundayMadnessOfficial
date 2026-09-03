import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/core/env.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/features/access/presentation/providers/access_providers.dart';

class SundayMadnessApp extends ConsumerWidget {
  const SundayMadnessApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = Env.instance;

    // Der Zustand der Codewall wird aus dem lokalen Speicher gelesen. Bis er
    // da ist, läuft der Router noch nicht: sonst würde er zuerst auf die
    // Codewall und nach dem Laden zurück umleiten — eine Kette, die GoRouter
    // als Zyklus erkennt und abbricht.
    if (ref.watch(accessGateProvider).isLoading) {
      return MaterialApp(
        title: config.appName,
        theme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        debugShowCheckedModeBanner: !config.environment.isProduction,
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp.router(
      title: config.appName,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: ref.watch(goRouterProvider),
      debugShowCheckedModeBanner: !config.environment.isProduction,
    );
  }
}
