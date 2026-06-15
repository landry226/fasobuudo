// ============================================================
// FICHIER TEMPLATE — À REMPLACER PAR flutterfire configure
// ============================================================
//
// Ce fichier est un template avec des valeurs placeholder.
// Il DOIT être remplacé avant de lancer l'application avec Firebase.
//
// Étapes :
//   1. Créer un projet Firebase sur console.firebase.google.com
//   2. Installer la CLI : dart pub global activate flutterfire_cli
//   3. Exécuter dans ce dossier : flutterfire configure
//   4. Le fichier lib/firebase_options.dart sera régénéré avec les vraies valeurs
//
// ============================================================

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError('Linux non supporté par ce projet Firebase.');
      default:
        throw UnsupportedError('Plateforme inconnue.');
    }
  }

  // ──────────────────────────────────────────────────────────
  // REMPLACEZ LES VALEURS CI-DESSOUS PAR CELLES DE VOTRE PROJET
  // ──────────────────────────────────────────────────────────

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBYH-fsmkep4P1XTZFoT6AFA0hVdR0a2t4',
    appId: '1:969440155153:web:013a584f3257dc401103b0',
    messagingSenderId: '969440155153',
    projectId: 'faso-buudo',
    authDomain: 'faso-buudo.firebaseapp.com',
    storageBucket: 'faso-buudo.firebasestorage.app',
    measurementId: 'G-NF9W6NZH3D',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCtRhikV4RyPm6lrm5cKbeq1jfL0gRjJEU',
    appId: '1:969440155153:android:2e60206899a3028f1103b0',
    messagingSenderId: '969440155153',
    projectId: 'faso-buudo',
    storageBucket: 'faso-buudo.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBn_PCjB_DLP3YjpCbpuTHZwZQ_vcQGjwg',
    appId: '1:969440155153:ios:11174d8dda04ab751103b0',
    messagingSenderId: '969440155153',
    projectId: 'faso-buudo',
    storageBucket: 'faso-buudo.firebasestorage.app',
    iosBundleId: 'com.example.fasobuudo',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBn_PCjB_DLP3YjpCbpuTHZwZQ_vcQGjwg',
    appId: '1:969440155153:ios:11174d8dda04ab751103b0',
    messagingSenderId: '969440155153',
    projectId: 'faso-buudo',
    storageBucket: 'faso-buudo.firebasestorage.app',
    iosBundleId: 'com.example.fasobuudo',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBYH-fsmkep4P1XTZFoT6AFA0hVdR0a2t4',
    appId: '1:969440155153:web:7624b4208a9c3c061103b0',
    messagingSenderId: '969440155153',
    projectId: 'faso-buudo',
    authDomain: 'faso-buudo.firebaseapp.com',
    storageBucket: 'faso-buudo.firebasestorage.app',
    measurementId: 'G-EMRKB9H4MG',
  );

}