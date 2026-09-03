import 'package:sunday_madness_official/features/access/domain/services/access_code_verifier.dart';

/// Der Einladungscode der Codewall — hinterlegt als PBKDF2-Abdruck.
///
/// **Rotation mit jedem Release:**
/// ```bash
/// dart run scripts/generate_access_code.dart
/// ```
/// Das Skript gibt den neuen Code und den passenden [digest] aus. Nur der
/// Abdruck kommt hierher; der Code selbst gehört in die Release-Notiz oder in
/// die Einladung, nicht ins Repository.
///
/// Sobald [digest] wechselt, passt der auf den Geräten gespeicherte Abdruck
/// nicht mehr und alle Nutzer landen wieder vor der Codewall.
abstract final class AccessCode {
  static const digest = AccessCodeDigest(
    salt: 'qCGzF4LOpvtC19V4o643fw==',
    hash: 'J6sCS10CBbe2cxBtGCgOdmaMZ8l5LoaUCv5E14T8avM=',
    iterations: 210000,
  );
}
