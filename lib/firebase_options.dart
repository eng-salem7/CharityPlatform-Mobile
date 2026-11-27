// Firebase configuration for the Charity Platform app.
//
// TODO (REQUIRED BEFORE RUNNING THE APP): Replace every placeholder value
// below with the real values of your Firebase project. Do NOT invent them:
// create a Firebase project in the Firebase console (or run
// `flutterfire configure` in the project directory once the project exists),
// which will overwrite this file with the real values and generate the
// matching `google-services.json` (Android) / `GoogleService-Info.plist`
// (iOS) files. Until then the app compiles, but Firebase Auth / Firestore
// calls will fail at runtime.
//
// The Android build also needs the `com.google.gms.google-services` Gradle
// plugin (added by `flutterfire configure`) together with a real
// `google-services.json` in `android/app/`.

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

  // TODO: replace with the real Android configuration from your Firebase
  // project (the values in `android/app/google-services.json`).
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'TODO-REPLACE-WITH-REAL-ANDROID-API-KEY',
    appId: 'TODO-REPLACE-WITH-REAL-ANDROID-APP-ID',
    messagingSenderId: 'TODO-REPLACE-WITH-REAL-SENDER-ID',
    projectId: 'TODO-REPLACE-WITH-REAL-PROJECT-ID',
    storageBucket: 'TODO-REPLACE-WITH-REAL-PROJECT-ID.firebasestorage.app',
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
