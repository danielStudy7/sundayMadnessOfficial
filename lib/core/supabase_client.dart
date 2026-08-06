import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/core/env.dart';

/// Kapselt Initialisierung und Zugriff auf den Supabase-Client.
abstract final class SupabaseInit {
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  /// Muss vor `runApp` laufen. Ohne konfigurierte Credentials wird
  /// bewusst nichts initialisiert, damit die App nicht beim Start crasht.
  static Future<void> ensureInitialized() async {
    if (_initialized || !Env.instance.isSupabaseConfigured) {
      return;
    }

    await Supabase.initialize(
      url: Env.instance.supabaseUrl,
      publishableKey: Env.instance.supabaseAnonKey,
    );
    _initialized = true;
  }
}

/// Zugriff auf den initialisierten Client — nur nach
/// [SupabaseInit.ensureInitialized] verwenden.
SupabaseClient get supabase => Supabase.instance.client;

/// Auth-Teil des Clients (Login, Session, Sign-out).
GoTrueClient get supabaseAuth => supabase.auth;
