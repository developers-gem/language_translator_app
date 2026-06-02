import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

class DefaultFirebaseOptions {
  // iOS configuration
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBiSfIGVhsOEeBH7ZlYUeds1MKJPpK90Zg',
    appId: '1:1063114720845:ios:676835e8f689286133fe04',
    messagingSenderId: '1063114720845',
    projectId: 'translator-e91a8',
    storageBucket: 'translator-e91a8.firebasestorage.app',
    iosBundleId: 'com.mothertonguetranslator.ios',
  );

  // Android configuration (if you have one)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBiSfIGVhsOEeBH7ZlYUeds1MKJPpK90Zg', // Get this from google-services.json
    appId: '1:1063114720845:ios:676835e8f689286133fe04',    // Get this from google-services.json
    messagingSenderId: '1063114720845',
    projectId: 'translator-e91a8',
    storageBucket: 'translator-e91a8.firebasestorage.app',
    // androidClientId: 'YOUR_ANDROID_CLIENT_ID', // Optional
  );

  // Web configuration (if needed)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: '1063114720845',
    projectId: 'translator-e91a8',
    authDomain: 'translator-e91a8.firebaseapp.com',
    storageBucket: 'translator-e91a8.firebasestorage.app',
    measurementId: 'G-MEASUREMENT_ID', // Optional, for Analytics
  );

  /// Returns the default Firebase options for the current platform
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return ios;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    } else if (defaultTargetPlatform == TargetPlatform.macOS) {
      // Return macOS config if you have one, otherwise fallback to iOS
      return ios;
    } else {
      throw UnsupportedError(
        'DefaultFirebaseOptions are not supported for this platform: $defaultTargetPlatform',
      );
    }
  }
}