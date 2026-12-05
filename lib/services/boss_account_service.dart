import 'package:bliss_mobile/shims/cloud_firestore_shim.dart';
import 'package:bliss_mobile/config/app_config.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class BossAccountService {
  static String get _bossUsername => AppConfig.bossDevUsername;
  static String get _bossPassword => AppConfig.bossDevPassword;
  static String get _bossHashedPassword =>
      sha256.convert(utf8.encode(_bossPassword)).toString();

  static Future<void> initializeBossAccount() async {
    if (!AppConfig.hasBossDevCredentials) {
      debugPrint(
          'Skipping boss account initialization: no dev credentials configured.');
      return;
    }
    try {
      await FirebaseFirestore.instance
          .collection('staff')
          .doc(_bossUsername)
          .set({
        'username': _bossUsername,
        'password': _bossHashedPassword,
        'role': 'boss',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Fail silently - credentials will still work offline
      debugPrint('Boss account initialization error: $e');
    }
  }

  static Future<bool> authenticateBoss(String username, String password) async {
    final hashedPassword = sha256.convert(utf8.encode(password)).toString();

    // Check boss credentials first (works offline)
    if (AppConfig.hasBossDevCredentials &&
        username == _bossUsername &&
        hashedPassword == _bossHashedPassword) {
      return true;
    }

    // Try to check against Firestore
    try {
      final doc = await FirebaseFirestore.instance
          .collection('staff')
          .doc(username)
          .get();
      if (doc.exists) {
        return doc.data()?['password'] == hashedPassword;
      }
    } catch (e) {
      // Firestore unavailable - continue without it
      debugPrint('Firestore error during authentication: $e');
    }

    return false;
  }
}
