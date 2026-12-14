// Konfigurasi Firebase project "elektro-827ce".
// Nilai diambil dari firebase_options.dart & google-services.json praktikum 10.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions hanya dikonfigurasi untuk Android dan Web. '
          'Jalankan FlutterFire CLI untuk platform lain.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAlh5VMIZEtrmjV_acme3LHdjWpHXclolw',
    appId: '1:66991523575:web:a2daa6ca5c421e979bb5f2',
    messagingSenderId: '66991523575',
    projectId: 'elektro-827ce',
    authDomain: 'elektro-827ce.firebaseapp.com',
    storageBucket: 'elektro-827ce.firebasestorage.app',
    measurementId: 'G-5F7Z94059E',
  );

  // Aplikasi Android terdaftar: com.polman.elektro
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDi2Lxyacol4Bcxhyw_I7VF3MXmufQsGVk',
    appId: '1:66991523575:android:fd90c2f9cd822ef69bb5f2',
    messagingSenderId: '66991523575',
    projectId: 'elektro-827ce',
    storageBucket: 'elektro-827ce.firebasestorage.app',
  );
}
