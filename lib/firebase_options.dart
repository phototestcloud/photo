import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    // Temporary fallback: use existing config for non-web platforms too.
    // Proper setup should be generated via `flutterfire configure`.
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return web;
      default:
        throw UnsupportedError(
          'Firebase options are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCrdc4FUPsuPny-fagsfngkjsRnt6Q1Ocg",
    authDomain: "photo-studio-8fbf0.firebaseapp.com",
    projectId: "photo-studio-8fbf0",
    storageBucket: "photo-studio-8fbf0.firebasestorage.app",
    messagingSenderId: "497675787100",
    appId: "1:497675787100:web:b0e2c90c1c31a99d967f99",
    measurementId: "G-XH1RLE1VWQ",
  );
}
