import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Clears app-specific session metadata on logout.
/// Supabase Auth persists the session itself via the SDK (shared_preferences).
class AuthSessionStore {
  AuthSessionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _lastUserIdKey = 'auth_last_user_id';

  final FlutterSecureStorage _storage;

  Future<void> rememberUserId(String userId) {
    return _storage.write(key: _lastUserIdKey, value: userId);
  }

  Future<String?> readLastUserId() {
    return _storage.read(key: _lastUserIdKey);
  }

  Future<void> clear() async {
    await _storage.delete(key: _lastUserIdKey);
  }
}
