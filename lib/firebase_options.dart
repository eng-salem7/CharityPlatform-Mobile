// Firebase configuration for the Charity Platform app.
//
// Android is configured from the real `android/app/google-services.json`
// (project charity-platform-b7aa9). Web / iOS / macOS / Windows still carry
// TODO placeholders: they were not in google-services.json, so do NOT use
// them — run `flutterfire configure` (after `firebase login`) to generate
// them from the Firebase project instead of inventing values.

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'run `flutterfire configure` to add a Firebase project.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // TODO: replace with the real web configuration from your Firebase project.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'TODO-REPLACE-WITH-REAL-WEB-API-KEY',
    appId: 'TODO-REPLACE-WITH-REAL-WEB-APP-ID',
    messagingSenderId: 'TODO-REPLACE-WITH-REAL-SENDER-ID',
    projectId: 'TODO-REPLACE-WITH-REAL-PROJECT-ID',
    authDomain: 'TODO-REPLACE-WITH-REAL-PROJECT-ID.firebaseapp.com',
    storageBucket: 'TODO-REPLACE-WITH-REAL-PROJECT-ID.firebasestorage.app',
  );

  // Android configuration from `android/app/google-services.json`
  // (project charity-platform-b7aa9).
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDdsDig531LkIrEI8B2IPQS69fOCVzHRqE',
    appId: '1:738097023310:android:b4b5bb660116259248761f',
    messagingSenderId: '738097023310',
    projectId: 'charity-platform-b7aa9',
    storageBucket: 'charity-platform-b7aa9.firebasestorage.app',
  );

  // TODO: replace with the real iOS configuration from your Firebase project.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'TODO-REPLACE-WITH-REAL-IOS-API-KEY',
    appId: 'TODO-REPLACE-WITH-REAL-IOS-APP-ID',
    messagingSenderId: 'TODO-REPLACE-WITH-REAL-SENDER-ID',
    projectId: 'TODO-REPLACE-WITH-REAL-PROJECT-ID',
    storageBucket: 'TODO-REPLACE-WITH-REAL-PROJECT-ID.firebasestorage.app',
    iosBundleId: 'com.charityplatform.charityPlatformMobile',
  );

  // TODO: replace with the real macOS configuration from your Firebase project.
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'TODO-REPLACE-WITH-REAL-MACOS-API-KEY',
    appId: 'TODO-REPLACE-WITH-REAL-MACOS-APP-ID',
    messagingSenderId: 'TODO-REPLACE-WITH-REAL-SENDER-ID',
    projectId: 'TODO-REPLACE-WITH-REAL-PROJECT-ID',
    storageBucket: 'TODO-REPLACE-WITH-REAL-PROJECT-ID.firebasestorage.app',
    iosBundleId: 'com.charityplatform.charityPlatformMobile',
  );

  // TODO: replace with the real Windows configuration from your Firebase project.
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'TODO-REPLACE-WITH-REAL-WINDOWS-API-KEY',
    appId: 'TODO-REPLACE-WITH-REAL-WINDOWS-APP-ID',
    messagingSenderId: 'TODO-REPLACE-WITH-REAL-SENDER-ID',
    projectId: 'TODO-REPLACE-WITH-REAL-PROJECT-ID',
    storageBucket: 'TODO-REPLACE-WITH-REAL-PROJECT-ID.firebasestorage.app',
  );
}
