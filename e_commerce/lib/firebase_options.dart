import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAKyFyJsP5jaoqq0uvBujfimpbwft00Auo',
    appId: '1:605434873765:android:9a46996560e79f6a25ca4c',
    messagingSenderId: '605434873765',
    projectId: 'kicksstore-smk-fatan',
    storageBucket: 'kicksstore-smk-fatan.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDA-MJ5G5vJK7CBCKtgUjJkWo85TXfM9zA',
    appId: '1:605434873765:ios:942fe85a8334c6c425ca4c',
    messagingSenderId: '605434873765',
    projectId: 'kicksstore-smk-fatan',
    storageBucket: 'kicksstore-smk-fatan.firebasestorage.app',
    iosBundleId: 'com.ecommerce.eCommerce',
  );
}
