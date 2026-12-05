class FirebaseOptions {
  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String storageBucket;
  final String? authDomain;
  final String? iosBundleId;
  final String? macosBundleId;

  const FirebaseOptions({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    required this.storageBucket,
    this.authDomain,
    this.iosBundleId,
    this.macosBundleId,
  });
}

class Firebase {
  static Future<void> initializeApp({FirebaseOptions? options}) async {
    // No-op for shim. Backend handles auth and storage.
    return;
  }
}
