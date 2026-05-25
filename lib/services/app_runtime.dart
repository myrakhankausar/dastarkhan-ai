import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

class AppRuntime {
  static bool _firebaseEnabled = false;

  static bool get isFirebaseEnabled => _firebaseEnabled;
  static bool get isDemoMode => !_firebaseEnabled;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _firebaseEnabled = true;
    } catch (e, stackTrace) {
      debugPrint('Firebase initialize failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      _firebaseEnabled = false;
    }
  }
}
