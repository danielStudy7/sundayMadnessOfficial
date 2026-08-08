import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/app/app.dart';
import 'package:sunday_madness_official/core/env.dart';
import 'package:sunday_madness_official/core/supabase_client.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = Env.instance;

  await SupabaseInit.ensureInitialized();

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
    '(${config.environment.name}, Supabase konfiguriert: '
    '${config.isSupabaseConfigured})',
  );

  if (!config.isSupabaseConfigured) {
    debugPrint(
      'WARNUNG: Ohne SUPABASE_URL/SUPABASE_ANON_KEY sind Login und '
      'Registrierung deaktiviert. Werte in config/env/dev.json eintragen '
      'und die App mit "make run-dev" starten.',
    );
  }
}
