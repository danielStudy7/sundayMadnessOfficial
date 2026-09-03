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
  /// Rechenzeit, nach der [deriveAsync] die Kontrolle abgibt. Ein Frame bei
  /// 60 Hz — kurz genug, dass Spinner und Fortschritt weiterlaufen.
  static const _sliceBudget = Duration(milliseconds: 16);

  /// Runden zwischen zwei Blicken auf die Uhr. Ohne diese Bündelung würde die
  /// Zeitmessung selbst ins Gewicht fallen.
  static const _roundsPerClockCheck = 500;

  /// Leitet den Abdruck für [normalizedCode] ab, ohne die Oberfläche
  /// einzufrieren.
  ///
  /// Die Ableitung ist bewusst teuer und läuft im Web auf demselben Thread wie
  /// die Oberfläche — Isolates gibt es dort nicht. Sie wird deshalb in
  /// Zeitscheiben zerlegt, zwischen denen der Browser ein Frame zeichnen kann.
  /// [onProgress] bekommt Werte von 0 bis 1.
  static Future<Uint8List> deriveAsync(
    String normalizedCode,
    AccessCodeDigest digest, {
    void Function(double progress)? onProgress,
  }) async {
    final state = _Pbkdf2(normalizedCode, digest);
    final slice = Stopwatch()..start();

    while (!state.isDone) {
      state.advance(_roundsPerClockCheck);

      if (slice.elapsedMicroseconds >= _sliceBudget.inMicroseconds) {
        onProgress?.call(state.progress);
        // Ein echter Timer-Tick, kein Microtask: nur so kommt der Browser
        // zwischen den Scheiben zum Zeichnen.
        await Future<void>.delayed(Duration.zero);
        slice.reset();
      }
    }

    onProgress?.call(1);
    return state.result;
  }

  /// Leitet den Abdruck in einem Zug ab.
  ///
  /// Für Tests und das Generator-Skript. In der App gehört [deriveAsync]
  /// hierher, sonst steht die Oberfläche.
  static Uint8List derive(String normalizedCode, AccessCodeDigest digest) {
    final state = _Pbkdf2(normalizedCode, digest);
    while (!state.isDone) {
      state.advance(digest.iterations);
    }
    return state.result;
  }

  /// Vergleicht einen bereits abgeleiteten Abdruck mit dem hinterlegten.
  static bool matchesDigest(List<int> derived, AccessCodeDigest digest) {
    return _constantTimeEquals(derived, base64Decode(digest.hash));
  }

  /// Prüft [input] in einem Zug. Für Tests und das Generator-Skript.
  static bool matches(String input, AccessCodeDigest digest) {
    final normalized = normalize(input);
    if (normalized.isEmpty) {
      return false;
    }
    return matchesDigest(derive(normalized, digest), digest);
  }

  /// Entfernt Leerzeichen und die Gruppentrennstriche, damit der Code sowohl
  /// abgetippt als auch eingefügt funktioniert. Groß- und Kleinschreibung
  /// bleiben erhalten.
  static String normalize(String input) {
    return input.replaceAll(RegExp(r'[\s-]'), '');
  }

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

/// Laufender Zustand einer PBKDF2-HMAC-SHA256-Ableitung.
///
/// Der gesuchte Schlüssel ist 32 Byte lang und damit genau so groß wie eine
/// SHA-256-Ausgabe. PBKDF2 braucht deshalb nur einen einzigen Block, und die
/// äußere Blockschleife des Standards fällt weg.
class _Pbkdf2 {
  _Pbkdf2(String normalizedCode, AccessCodeDigest digest)
      : _hmac = Hmac(sha256, utf8.encode(normalizedCode)),
        _iterations = digest.iterations {
    _previous = _hmac.convert([
      ...base64Decode(digest.salt),
      ...const [0, 0, 0, 1],
    ]).bytes;
    _accumulator = Uint8List.fromList(_previous);
  }

  final Hmac _hmac;
  final int _iterations;

  late List<int> _previous;
  late Uint8List _accumulator;

  /// Die erste Runde steckt schon im Konstruktor.
  int _round = 1;

  bool get isDone => _round >= _iterations;

  double get progress => _round / _iterations;

  Uint8List get result => _accumulator;

  /// Rechnet bis zu [rounds] weitere Runden.
  void advance(int rounds) {
    final until = _round + rounds < _iterations ? _round + rounds : _iterations;

    for (; _round < until; _round++) {
      _previous = _hmac.convert(_previous).bytes;
      for (var i = 0; i < _accumulator.length; i++) {
        _accumulator[i] ^= _previous[i];
      }
    }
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
