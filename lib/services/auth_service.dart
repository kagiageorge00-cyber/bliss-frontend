import 'dart:developer' as developer;
import 'package:bliss_mobile/shims/firebase_auth_shim.dart' as fb;
import 'package:bliss_mobile/shims/cloud_firestore_shim.dart';
import '../models/user.dart';
import '../models/user_role.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  final _auth = fb.FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  // Stream of current user with role
  Stream<User?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) return null;
      return await getUserFromFirestore(fbUser.uid);
    });
  }

  // Get current user (sync - may be null)
  User? get currentUser {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return null;
    // This is a synchronous getter, so we can't await Firestore
    // Use authStateChanges stream or getUserAsync instead
    return null;
  }

  // Get current user async
  Future<User?> getCurrentUserAsync() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return null;
    return await getUserFromFirestore(fbUser.uid);
  }

  // Get user from Firestore
  Future<User?> getUserFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return User.fromMap(doc.data()!, uid);
      }
      return null;
    } catch (e) {
      authLog('❌ Error getting user from Firestore: $e');
      return null;
    }
  }

  // Sign up with email and password
  Future<User?> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    try {
      final fbUser = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = User(
        uid: fbUser.user.uid,
        email: email,
        displayName: displayName,
        role: role,
        kycVerified: false,
        createdAt: DateTime.now(),
      );

      // Save user to Firestore
      await _firestore
          .collection('users')
          .doc(fbUser.user.uid)
          .set(user.toMap());

      authLog('✅ User signed up: ${fbUser.user.email}');
      return user;
    } on fb.FirebaseAuthException catch (e) {
      authLog('❌ Sign up error: ${e.message}');
      rethrow;
    }
  }

  // Login with email and password
  Future<User?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final fbUser = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = await getUserFromFirestore(fbUser.user.uid);
      authLog('✅ User logged in: ${fbUser.user.email}');
      return user;
    } on fb.FirebaseAuthException catch (e) {
      authLog('❌ Login error: ${e.message}');
      rethrow;
    }
  }

  // Update user role (admin only)
  Future<void> updateUserRole({
    required String userId,
    required UserRole newRole,
  }) async {
    try {
      // Check if current user is admin
      final currentUser = await getCurrentUserAsync();
      if (currentUser?.role != UserRole.admin) {
        throw Exception('Only admins can update user roles');
      }

      await _firestore.collection('users').doc(userId).update({
        'role': newRole.value,
      });

      authLog('✅ User role updated: $userId → ${newRole.value}');
    } catch (e) {
      authLog('❌ Error updating user role: $e');
      rethrow;
    }
  }

  // Verify KYC (admin only)
  Future<void> verifyKYC({required String userId}) async {
    try {
      final currentUser = await getCurrentUserAsync();
      if (currentUser?.role != UserRole.admin) {
        throw Exception('Only admins can verify KYC');
      }

      await _firestore.collection('users').doc(userId).update({
        'kycVerified': true,
      });

      authLog('✅ KYC verified for user: $userId');
    } catch (e) {
      authLog('❌ Error verifying KYC: $e');
      rethrow;
    }
  }

  // Check if user has permission for action
  Future<bool> hasPermission(String action) async {
    final user = await getCurrentUserAsync();
    if (user == null) return false;

    switch (action) {
      case 'view_financial_dashboard':
        return user.role.isAdmin;
      case 'post_jobs':
        return user.role.isEmployer || user.role.isAdmin;
      case 'manage_candidates':
        return user.role.isAgent || user.role.isAdmin;
      case 'apply_for_jobs':
        return user.role.isCandidate;
      case 'manage_staff':
        return user.role.isStaff || user.role.isAdmin;
      default:
        return false;
    }
  }

  // Get all users with specific role (admin only)
  Future<List<User>> getUsersByRole(UserRole role) async {
    try {
      final currentUser = await getCurrentUserAsync();
      if (currentUser?.role != UserRole.admin) {
        throw Exception('Only admins can query users');
      }

      final query = await _firestore
          .collection('users')
          .where('role', isEqualTo: role.value)
          .get();

      return query.docs
          .map((doc) => User.fromMap(doc.data()!, doc.id))
          .toList();
    } catch (e) {
      authLog('❌ Error getting users by role: $e');
      return [];
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      _auth.signOut();
      authLog('✅ User logged out');
    } catch (e) {
      authLog('❌ Logout error: $e');
      rethrow;
    }
  }

  // Delete account
  Future<void> deleteAccount({required String uid}) async {
    try {
      // Delete from Firestore first
      await _firestore.collection('users').doc(uid).delete();

      // Then delete Firebase Auth user (requires reauthentication)
      await _auth.currentUser?.delete();
      authLog('✅ Account deleted: $uid');
    } catch (e) {
      authLog('❌ Error deleting account: $e');
      rethrow;
    }
  }
}

void authLog(String message) {
  developer.log(message, name: 'AuthService');
}
