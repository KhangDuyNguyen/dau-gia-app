// FILE MẪU — được commit lên Git, KHÔNG chứa key thật.
//
// File thật `lib/firebase_options.dart` bị .gitignore chặn. Cách có file thật:
//   1) Trưởng nhóm gửi qua nhóm chat riêng -> chép vào lib/firebase_options.dart
//   2) Hoặc tự chạy `flutterfire configure` (cần quyền vào project Firebase).
// Nếu chỉ muốn `flutter analyze` chạy được: chép file này thành
// lib/firebase_options.dart (app sẽ không kết nối Firebase được).
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('App chỉ hỗ trợ Android.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('App chỉ hỗ trợ Android.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'your-project-id',
    storageBucket: 'your-project-id.firebasestorage.app',
  );
}
