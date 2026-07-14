import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "package:sunday_madness_official/features/home/presentation/pages/home_page.dart";

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: HomePage.routePath,
    routes: [
      GoRoute(
        path: HomePage.routePath,
        name: HomePage.routeName,
        builder: (context, state) => const HomePage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text("Seite nicht gefunden")),
      body: Center(
        child: Text("Route nicht gefunden: ${state.uri}"),
      ),
    ),
  );
}
