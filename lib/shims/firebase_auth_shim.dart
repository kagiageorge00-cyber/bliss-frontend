import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class User {
  final String uid;
  final Map<String, dynamic> data;
  User(this.uid, this.data);

  String get email => data['email']?.toString() ?? '';

  Future<void> delete() async {
    final token = FirebaseAuth.instance._token;
    if (token == null) {
      throw Exception('No authenticated user token available');
    }

    final url = Uri.parse('${AppConfig.backendUrl}/api/auth/user/$uid');
    final resp = await http.delete(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });

    if (resp.statusCode != 200 && resp.statusCode != 204) {
      throw Exception('Failed to delete user account');
    }
  }
}

class UserCredential {
  final User user;
  final String? token;
  UserCredential({required this.user, this.token});
}

class FirebaseAuthException implements Exception {
  final String code;
  final String? message;
  FirebaseAuthException({required this.code, this.message});

  @override
  String toString() => 'FirebaseAuthException($code): ${message ?? ''}';
}

class FirebaseAuth {
  FirebaseAuth._();
  static final FirebaseAuth instance = FirebaseAuth._();

  User? _currentUser;
  String? _token;

  User? get currentUser => _currentUser;
  String? get authToken => _token;
  String? get currentUserId => _currentUser?.uid;

  Stream<User?> authStateChanges() async* {
    if (_currentUser != null) {
      yield _currentUser;
    } else {
      yield null;
    }
  }

  Future<UserCredential> signInWithEmailAndPassword(
      {required String email, required String password}) async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/auth/login');
    try {
      final resp = await http.post(url,
          body: jsonEncode({'identifier': email, 'password': password}),
          headers: {'Content-Type': 'application/json'});
      if (resp.statusCode == 200) {
        final body = jsonDecode(resp.body);
        final userMap = body['user'] ?? {'id': body['candidateId'] ?? email};
        final uid =
            (userMap['id'] ?? userMap['_id'] ?? userMap['candidateId'] ?? email)
                .toString();
        _token = body['token'] ?? body['token'];
        _currentUser = User(uid, Map<String, dynamic>.from(userMap));
        return UserCredential(user: _currentUser!, token: _token);
      }
      // Try bliss-auth endpoint as fallback
      final alt = await _tryAltLogin(email, password);
      return alt;
    } catch (err) {
      rethrow;
    }
  }

  Future<UserCredential> _tryAltLogin(
      String identifier, String password) async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/bliss-auth/login');
    final resp = await http.post(url,
        body: jsonEncode({'identifier': identifier, 'password': password}),
        headers: {'Content-Type': 'application/json'});
    if (resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      final userMap = body['user'] ?? {};
      final uid = (userMap['id'] ?? userMap['_id'] ?? identifier).toString();
      _token = body['token'];
      _currentUser = User(uid, Map<String, dynamic>.from(userMap));
      return UserCredential(user: _currentUser!, token: _token);
    }
    throw Exception('Login failed: ${resp.statusCode}');
  }

  Future<UserCredential> createUserWithEmailAndPassword(
      {required String email, required String password}) async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/bliss-auth/register');
    final resp = await http.post(url,
        body: jsonEncode({
          'fullName': email,
          'email': email,
          'phone': '',
          'country': '',
          'password': password,
          'confirmPassword': password
        }),
        headers: {'Content-Type': 'application/json'});
    if (resp.statusCode == 201 || resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      final userMap = body['user'] ?? {};
      final uid = (userMap['id'] ?? userMap['_id'] ?? email).toString();
      _token = body['token'];
      _currentUser = User(uid, Map<String, dynamic>.from(userMap));
      return UserCredential(user: _currentUser!, token: _token);
    }
    throw Exception('Registration failed: ${resp.statusCode}');
  }

  void signOut() {
    _currentUser = null;
    _token = null;
  }
}
