import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/core/env.dart';

void main() {
  test('leere Werte gelten als nicht konfiguriert', () {
    expect(const Env.test().isSupabaseConfigured, isFalse);
  });

  test('unersetzte Vorlagenwerte gelten als nicht konfiguriert', () {
    const config = Env.test(
      supabaseUrl: 'https://your-project-ref.supabase.co',
      supabaseAnonKey: 'your-anon-key',
    );

    expect(config.isSupabaseConfigured, isFalse);
  });

  test('echte Werte gelten als konfiguriert', () {
    const config = Env.test(
      supabaseUrl: 'https://abcdefgh.supabase.co',
      supabaseAnonKey: 'sb-publishable-key',
    );

    expect(config.isSupabaseConfigured, isTrue);
  });
}
