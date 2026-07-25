import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/app/app.dart';
import 'package:sunday_madness_official/core/config/app_config.dart';
import 'package:sunday_madness_official/core/config/firebase_options.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.instance;

  if (config.isFirebaseConfigured) {
    await Firebase.initializeApp(
      options: FirebaseOptionsFactory.fromConfig(config),
    );
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(
    const ProviderScope(
      child: SundayMadnessApp(),
    ),
  );

  debugPrint(
    'Sunday Madness gestartet '
    '(${config.environment.name}, ${config.apiBaseUrl})',
  );
}
