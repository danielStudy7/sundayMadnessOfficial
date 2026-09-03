import 'package:shared_preferences/shared_preferences.dart';

/// Merkt sich, dass auf diesem Gerät ein gültiger Einladungscode eingegeben
/// wurde.
///
/// Gespeichert wird der PBKDF2-Abdruck des Codes, nicht der Code. Er steht so
/// schon im App-Bundle, verrät also nichts Neues — dient aber als Version:
/// wechselt der Code mit einem Release, passt der abgelegte Wert nicht mehr
/// und die Codewall greift erneut.
abstract interface class AccessGateStore {
  Future<String?> readUnlockedDigest();

  Future<void> writeUnlockedDigest(String digest);
}

class SharedPreferencesAccessGateStore implements AccessGateStore {
  static const _key = 'access_gate_digest';

  @override
  Future<String?> readUnlockedDigest() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_key);
  }

  @override
  Future<void> writeUnlockedDigest(String digest) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, digest);
  }
}
