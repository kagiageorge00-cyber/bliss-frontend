import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StaffAuth {
  static const String _tokenKey = 'staff_auth_token';
  static const String _staffKey = 'staff_auth_user';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> saveStaff(Map<String, dynamic> staff) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_staffKey, jsonEncode(staff));
  }

  static Future<Map<String, dynamic>?> getStaff() async {
    final prefs = await SharedPreferences.getInstance();
    final rawStaff = prefs.getString(_staffKey);
    if (rawStaff == null || rawStaff.isEmpty) return null;
    final decoded = jsonDecode(rawStaff);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_staffKey);
  }
}
