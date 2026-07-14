import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:sunday_madness_official/app.dart";
import "package:sunday_madness_official/core/config/app_config.dart";

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.instance;

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const SundayMadnessApp());

  debugPrint(
    "Sunday Madness gestartet "
    "(${config.environment.name}, ${config.apiBaseUrl})",
  );
}
