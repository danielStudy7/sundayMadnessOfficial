// ignore_for_file: avoid_print — Kommandozeilen-Skript, die Ausgabe ist der Zweck.
//
// Erzeugt einen neuen Einladungscode für die Codewall und den dazu passenden
// PBKDF2-Abdruck.
//
//   dart run scripts/generate_access_code.dart
//
// Der Code erscheint nur in der Ausgabe und darf nicht ins Repository wandern.
// In den Quelltext kommt ausschließlich der ausgegebene `AccessCodeDigest`,
// den du in lib/core/constants/access_code.dart einsetzt.
//
// Mit jedem Release neu ausführen: sobald der Abdruck wechselt, passt der auf
// den Geräten gespeicherte Wert nicht mehr und alle müssen den neuen Code
// eingeben.

import 'dart:convert';
import 'dart:math';

import 'package:sunday_madness_official/features/access/domain/services/access_code_verifier.dart';

/// Ohne `-` (dient als Gruppentrenner) und ohne Zeichen, die beim Kopieren
/// gern ersetzt werden (Anführungszeichen, Backslash, Backtick).
const _alphabet =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
    'abcdefghijklmnopqrstuvwxyz'
    '0123456789'
    '!#\$%&*+=?@^_~';

const _groupCount = 4;
const _groupLength = 8;
const _iterations = 210000;

void main() {
  final random = Random.secure();
  final characters = List.generate(
    _groupCount * _groupLength,
    (_) => _alphabet[random.nextInt(_alphabet.length)],
  );

  final groups = <String>[];
  for (var i = 0; i < characters.length; i += _groupLength) {
    groups.add(characters.sublist(i, i + _groupLength).join());
  }
  final code = groups.join('-');

  final salt = List.generate(16, (_) => random.nextInt(256));
  final digest = AccessCodeDigest(
    salt: base64Encode(salt),
    hash: '',
    iterations: _iterations,
  );

  final stopwatch = Stopwatch()..start();
  final hash = AccessCodeVerifier.derive(
    AccessCodeVerifier.normalize(code),
    digest,
  );
  stopwatch.stop();

  final entropy = characters.length * (log(_alphabet.length) / log(2));

  print('');
  print('Einladungscode (nur hier ausgegeben, nicht committen):');
  print('');
  print('    $code');
  print('');
  print(
    'Entropie: ${entropy.toStringAsFixed(0)} Bit '
    '(${characters.length} Zeichen aus ${_alphabet.length})',
  );
  print(
    'Ableitung: ${stopwatch.elapsedMilliseconds} ms native, '
    'im Browser grob 3–5x langsamer',
  );
  print('');
  print('Nach lib/core/constants/access_code.dart übertragen:');
  print('');
  print('  static const digest = AccessCodeDigest(');
  print("    salt: '${digest.salt}',");
  print("    hash: '${base64Encode(hash)}',");
  print('    iterations: $_iterations,');
  print('  );');
  print('');
}
