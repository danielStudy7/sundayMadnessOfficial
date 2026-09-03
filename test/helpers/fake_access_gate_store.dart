import 'package:sunday_madness_official/core/constants/access_code.dart';
import 'package:sunday_madness_official/features/access/data/local/access_gate_store.dart';

/// Codewall-Store für Tests.
///
/// Standardmäßig offen, damit Tests, die die App nur booten, nicht erst den
/// Einladungscode eingeben müssen. `FakeAccessGateStore(unlocked: false)`
/// prüft die Wand selbst.
class FakeAccessGateStore implements AccessGateStore {
  FakeAccessGateStore({this.unlocked = true, String? digestHash})
      : digestHash = digestHash ?? AccessCode.digest.hash;

  final bool unlocked;

  /// Der Abdruck, der als "schon freigeschaltet" gilt. Muss zum überschriebenen
  /// `accessCodeDigestProvider` passen.
  final String digestHash;

  String? written;

  @override
  Future<String?> readUnlockedDigest() async {
    return unlocked ? digestHash : null;
  }

  @override
  Future<void> writeUnlockedDigest(String digest) async {
    written = digest;
  }
}
