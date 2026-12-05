import 'package:firebase_core/firebase_core.dart' as firebase;
import 'package:bliss_mobile/firebase_options.dart';

class FirebaseBootstrapService {
  FirebaseBootstrapService._();

  static Future<void>? _initialization;

  static Future<void> ensureInitialized() {
    if (firebase.Firebase.apps.isNotEmpty) return Future<void>.value();
    return _initialization ??= _initialize().whenComplete(() {
      _initialization = null;
    });
  }

  static Future<void> _initialize() async {
    final options = DefaultFirebaseOptions.currentPlatform;
    await firebase.Firebase.initializeApp(
      options: firebase.FirebaseOptions(
        apiKey: options.apiKey,
        appId: options.appId,
        messagingSenderId: options.messagingSenderId,
        projectId: options.projectId,
        storageBucket: options.storageBucket,
        authDomain: options.authDomain,
        iosBundleId: options.iosBundleId,
      ),
    );
  }
}
