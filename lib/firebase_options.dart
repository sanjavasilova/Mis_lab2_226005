import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBsN-cVuRCopisUvtyQY06nh2amXNPYQLM',
    appId: '1:1022227158814:android:1d81bf46844e303123db0f',
    messagingSenderId: '1022227158814',
    projectId: 'the-meal-android',
    storageBucket: 'the-meal-android.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBfMjBtNwGjhV2QAY7HHV_4_YqD4vlV2So',
    appId: '1:1022227158814:ios:2a69c0854897343623db0f',
    messagingSenderId: '1022227158814',
    projectId: 'the-meal-android',
    storageBucket: 'the-meal-android.firebasestorage.app',
    iosBundleId: 'com.example.theMeal',
  );

}
