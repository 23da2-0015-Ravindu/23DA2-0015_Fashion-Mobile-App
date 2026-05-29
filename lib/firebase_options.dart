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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA-1d3YpXSMz-dStF8aP4uOPR6-9X5Q9dE',
    appId: '1:1093569764884:web:b358627f2b44ee724e5101',
    messagingSenderId: '1093569764884',
    projectId: 'ravindu-fashion-app',
    authDomain: 'ravindu-fashion-app.firebaseapp.com',
    storageBucket: 'ravindu-fashion-app.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDaaaG444wKza31TnVyagOfo0MH0E682Mg',
    appId: '1:1093569764884:android:8950218c329625514e5101',
    messagingSenderId: '1093569764884',
    projectId: 'ravindu-fashion-app',
    storageBucket: 'ravindu-fashion-app.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDCYE7Sw5t967_0RC5S1HdEIH4PKHU4UlA',
    appId: '1:1093569764884:ios:6eb866f54292299b4e5101',
    messagingSenderId: '1093569764884',
    projectId: 'ravindu-fashion-app',
    storageBucket: 'ravindu-fashion-app.firebasestorage.app',
    iosBundleId: 'com.fashionstore.fashionApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA-1d3YpXSMz-dStF8aP4uOPR6-9X5Q9dE',
    appId: '1:1093569764884:web:327cb9be210f669e4e5101',
    messagingSenderId: '1093569764884',
    projectId: 'ravindu-fashion-app',
    authDomain: 'ravindu-fashion-app.firebaseapp.com',
    storageBucket: 'ravindu-fashion-app.firebasestorage.app',
  );
}
