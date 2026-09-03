import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Prüft den Einladungscode der Codewall gegen einen PBKDF2-Abdruck.
///
/// Der Klartext-Code steht bewusst nirgends im Quelltext. Eine Flutter-Web-App
/// wird als JavaScript ausgeliefert und lässt sich lesen — eine Konstante mit
/// dem Code wäre dort in Sekunden gefunden. Hinterlegt ist deshalb nur
/// PBKDF2-HMAC-SHA256 über den Code, mit Salt und hoher Iterationszahl. Aus
/// dem Abdruck lässt sich der Code nicht zurückrechnen, und Durchprobieren
/// kostet pro Versuch die volle Ableitungszeit.
///
/// Das macht die Codewall zu einer wirksamen Hürde gegen Fremde, aber nicht zu
/// einer Zugriffskontrolle für Daten: die Absicherung der Ligadaten leisten
/// weiterhin Supabase-Auth und die RLS-Policies.
abstract final class AccessCodeVerifier {
  /// Länge des abgeleiteten Schlüssels in Bytes.
  static const _keyLength = 32;

  /// Vergleicht [input] mit dem hinterlegten Abdruck.
  static bool matches(String input, AccessCodeDigest digest) {
    final normalized = normalize(input);
    if (normalized.isEmpty) {
      return false;
    }
    return _constantTimeEquals(
      derive(normalized, digest),
      base64Decode(digest.hash),
    );
  }

  /// Leitet den Abdruck für [normalizedCode] ab.
  ///
  /// Auch der Wert im lokalen Speicher ist dieser Abdruck — wird der Code mit
  /// einem Release getauscht, passt der gespeicherte Wert nicht mehr und alle
  /// Geräte landen wieder vor der Codewall.
  static Uint8List derive(String normalizedCode, AccessCodeDigest digest) {
    return _pbkdf2(
      password: utf8.encode(normalizedCode),
      salt: base64Decode(digest.salt),
      iterations: digest.iterations,
      keyLength: _keyLength,
    );
  }

  /// Entfernt Leerzeichen und die Gruppentrennstriche, damit der Code sowohl
  /// abgetippt als auch eingefügt funktioniert. Groß- und Kleinschreibung
  /// bleiben erhalten.
  static String normalize(String input) {
    return input.replaceAll(RegExp(r'[\s-]'), '');
  }

  static Uint8List _pbkdf2({
    required List<int> password,
    required List<int> salt,
    required int iterations,
    required int keyLength,
  }) {
    final hmac = Hmac(sha256, password);
    final output = BytesBuilder();

    for (var block = 1; output.length < keyLength; block++) {
      var previous = hmac.convert([...salt, ..._bigEndian32(block)]).bytes;
      final accumulator = Uint8List.fromList(previous);

      for (var round = 1; round < iterations; round++) {
        previous = hmac.convert(previous).bytes;
        for (var i = 0; i < accumulator.length; i++) {
          accumulator[i] ^= previous[i];
        }
      }

      output.add(accumulator);
    }

    return Uint8List.sublistView(output.toBytes(), 0, keyLength);
  }

  static List<int> _bigEndian32(int value) => [
    (value >> 24) & 0xff,
    (value >> 16) & 0xff,
    (value >> 8) & 0xff,
    value & 0xff,
  ];

  /// Vergleicht ohne frühen Abbruch, damit die Laufzeit nichts über die Zahl
  /// der übereinstimmenden Bytes verrät.
  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) {
      return false;
    }
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}

/// Salt, Iterationszahl und erwarteter PBKDF2-Abdruck eines Einladungscodes.
class AccessCodeDigest {
  const AccessCodeDigest({
    required this.salt,
    required this.hash,
    required this.iterations,
  });

  /// Base64-kodierter Salt.
  final String salt;

  /// Base64-kodierter PBKDF2-Abdruck des Codes.
  final String hash;

  final int iterations;
}
