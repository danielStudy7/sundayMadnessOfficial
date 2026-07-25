import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:sunday_madness_official/core/config/app_config.dart';

abstract final class FirebaseOptionsFactory {
  static FirebaseOptions fromConfig(AppConfig config) {
    if (!config.isFirebaseConfigured) {
      throw StateError(
        'Firebase is not configured. Set FIREBASE_* dart-defines or run '
        'flutterfire configure.',
      );
    }

    if (kIsWeb) {
      return FirebaseOptions(
        apiKey: config.firebaseApiKey,
        appId: config.firebaseAppId,
        messagingSenderId: config.firebaseMessagingSenderId,
        projectId: config.firebaseProjectId,
        authDomain: config.firebaseAuthDomain,
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return FirebaseOptions(
          apiKey: config.firebaseApiKey,
          appId: config.firebaseAppId,
          messagingSenderId: config.firebaseMessagingSenderId,
          projectId: config.firebaseProjectId,
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return FirebaseOptions(
          apiKey: config.firebaseApiKey,
          appId: config.firebaseAppId,
          messagingSenderId: config.firebaseMessagingSenderId,
          projectId: config.firebaseProjectId,
          iosBundleId: config.firebaseIosBundleId,
        );
      default:
        return FirebaseOptions(
          apiKey: config.firebaseApiKey,
          appId: config.firebaseAppId,
          messagingSenderId: config.firebaseMessagingSenderId,
          projectId: config.firebaseProjectId,
        );
    }
  }
}
