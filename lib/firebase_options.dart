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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD6255MKpkITlh1AKERJ9XrhwfsmNKxBbM',
    appId: '1:164531003367:web:5c4fa74f38b82d7723a742',
    messagingSenderId: '164531003367',
    projectId: 'fir-test-9c9ee',
    authDomain: 'fir-test-9c9ee.firebaseapp.com',
    storageBucket: 'fir-test-9c9ee.firebasestorage.app',
    measurementId: 'G-0ZCVSRN55G',
  );

  // Replace these placeholders by running: flutterfire configure

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAoRxCsZagiAeRooRTEIa_-lVu9YttAEPE',
    appId: '1:164531003367:android:6baf8bf3f69354af23a742',
    messagingSenderId: '164531003367',
    projectId: 'fir-test-9c9ee',
    storageBucket: 'fir-test-9c9ee.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC1MX9Gok7klYfvAetkoutQ_AX9HKgwBSQ',
    appId: '1:164531003367:ios:4a0a44b73aa7f78423a742',
    messagingSenderId: '164531003367',
    projectId: 'fir-test-9c9ee',
    storageBucket: 'fir-test-9c9ee.firebasestorage.app',
    androidClientId:
        '164531003367-s1amngvn2j22h4p6lsdrv8jfr7e32kcm.apps.googleusercontent.com',
    iosClientId:
        '164531003367-3ud4gn10kh6m2k6nhtlfk1matdh5q18r.apps.googleusercontent.com',
    iosBundleId: 'com.example.demoTest',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC1MX9Gok7klYfvAetkoutQ_AX9HKgwBSQ',
    appId: '1:164531003367:ios:4a0a44b73aa7f78423a742',
    messagingSenderId: '164531003367',
    projectId: 'fir-test-9c9ee',
    storageBucket: 'fir-test-9c9ee.firebasestorage.app',
    androidClientId:
        '164531003367-s1amngvn2j22h4p6lsdrv8jfr7e32kcm.apps.googleusercontent.com',
    iosClientId:
        '164531003367-3ud4gn10kh6m2k6nhtlfk1matdh5q18r.apps.googleusercontent.com',
    iosBundleId: 'com.example.demoTest',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD6255MKpkITlh1AKERJ9XrhwfsmNKxBbM',
    appId: '1:164531003367:web:9fb8b9f3f887005723a742',
    messagingSenderId: '164531003367',
    projectId: 'fir-test-9c9ee',
    authDomain: 'fir-test-9c9ee.firebaseapp.com',
    storageBucket: 'fir-test-9c9ee.firebasestorage.app',
    measurementId: 'G-Y2KZSZQZKH',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.firebasestorage.app',
  );
}
