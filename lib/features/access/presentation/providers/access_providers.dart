import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/core/constants/access_code.dart';
import 'package:sunday_madness_official/features/access/data/local/access_gate_store.dart';
import 'package:sunday_madness_official/features/access/domain/services/access_code_verifier.dart';

final accessGateStoreProvider = Provider<AccessGateStore>((ref) {
  return SharedPreferencesAccessGateStore();
});

/// Der geprüfte Abdruck. Als Provider, damit Tests ihn gegen einen eigenen
/// Code tauschen können — der echte steht bewusst nicht im Repository.
final accessCodeDigestProvider = Provider<AccessCodeDigest>((ref) {
  return AccessCode.digest;
});

/// Zustand der Codewall.
class AccessGateState {
  const AccessGateState({required this.isLoading, required this.isUnlocked});

  const AccessGateState.loading() : isLoading = true, isUnlocked = false;

  /// Solange der gespeicherte Abdruck gelesen wird, gilt die Wand als zu —
  /// so blitzt kein Inhalt auf, bevor der Code geprüft ist.
  final bool isLoading;

  final bool isUnlocked;
}

final accessGateProvider =
    NotifierProvider<AccessGateNotifier, AccessGateState>(
      AccessGateNotifier.new,
    );

class AccessGateNotifier extends Notifier<AccessGateState> {
  @override
  AccessGateState build() {
    _restore();
    return const AccessGateState.loading();
  }

  Future<void> _restore() async {
    final stored = await ref.read(accessGateStoreProvider).readUnlockedDigest();
    state = AccessGateState(
      isLoading: false,
      isUnlocked: stored == ref.read(accessCodeDigestProvider).hash,
    );
  }

  /// Prüft [input] und öffnet die Wand bei Erfolg. Gibt `false` zurück, wenn
  /// der Code nicht passt.
  ///
  /// [onProgress] meldet den Fortschritt der Ableitung von 0 bis 1 — sie
  /// dauert bewusst lange, das gehört zum Schutz des Abdrucks.
  Future<bool> unlock(
    String input, {
    void Function(double progress)? onProgress,
  }) async {
    final digest = ref.read(accessCodeDigestProvider);
    final normalized = AccessCodeVerifier.normalize(input);
    if (normalized.isEmpty) {
      return false;
    }

    // Genau eine Ableitung: ihr Ergebnis dient zugleich als Vergleichswert
    // und als das, was gespeichert wird.
    final derived = await AccessCodeVerifier.deriveAsync(
      normalized,
      digest,
      onProgress: onProgress,
    );

    if (!AccessCodeVerifier.matchesDigest(derived, digest)) {
      return false;
    }

    await ref
        .read(accessGateStoreProvider)
        .writeUnlockedDigest(base64Encode(derived));

    state = const AccessGateState(isLoading: false, isUnlocked: true);
    return true;
  }
}
