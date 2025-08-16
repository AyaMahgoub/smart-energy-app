import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA-DUMMY-KEY-FOR-EXAMPLE',
    appId: '1:1234567890:android:abcdefghijklmnop',
    messagingSenderId: '1234567890',
    projectId: 'smartWatts',
    databaseURL: 'https://smartwatts-default-rtdb.firebaseio.com',
    storageBucket: 'smartwatts.appspot.com',
  );
}