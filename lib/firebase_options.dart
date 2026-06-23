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
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBNv5XvvGKrg3JcEKAsoYzPlG8aJUOshno',
    appId: '1:218433848372:web:75455e775b575c0fb5b661',
    messagingSenderId: '218433848372',
    projectId: 'gym-membership-ubm',
    authDomain: 'gym-membership-ubm.firebaseapp.com',
    databaseURL: 'https://gym-membership-ubm-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gym-membership-ubm.firebasestorage.app',
    measurementId: 'G-BN3H5792T7',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCqm4IbhI9YCXx6K8W79qUFr9DuPmbhqvg',
    appId: '1:218433848372:android:da1541073ed0b05fb5b661',
    messagingSenderId: '218433848372',
    projectId: 'gym-membership-ubm',
    databaseURL: 'https://gym-membership-ubm-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gym-membership-ubm.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAx2F16W3PA_c1Njk9oUUqG0HjQS6TD0bE',
    appId: '1:218433848372:ios:714e26b5e7f6a2f8b5b661',
    messagingSenderId: '218433848372',
    projectId: 'gym-membership-ubm',
    databaseURL: 'https://gym-membership-ubm-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gym-membership-ubm.firebasestorage.app',
    iosBundleId: 'com.example.flutterApplication1',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAx2F16W3PA_c1Njk9oUUqG0HjQS6TD0bE',
    appId: '1:218433848372:ios:714e26b5e7f6a2f8b5b661',
    messagingSenderId: '218433848372',
    projectId: 'gym-membership-ubm',
    databaseURL: 'https://gym-membership-ubm-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gym-membership-ubm.firebasestorage.app',
    iosBundleId: 'com.example.flutterApplication1',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBNv5XvvGKrg3JcEKAsoYzPlG8aJUOshno',
    appId: '1:218433848372:web:75bc055b2de88c90b5b661',
    messagingSenderId: '218433848372',
    projectId: 'gym-membership-ubm',
    authDomain: 'gym-membership-ubm.firebaseapp.com',
    databaseURL: 'https://gym-membership-ubm-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gym-membership-ubm.firebasestorage.app',
    measurementId: 'G-H929QVC919',
  );

}