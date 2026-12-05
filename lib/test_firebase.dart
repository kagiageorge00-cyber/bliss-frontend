import 'package:flutter/material.dart';
import 'package:bliss_mobile/shims/firebase_core_shim.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  debugPrint("Firebase initialized");
}
