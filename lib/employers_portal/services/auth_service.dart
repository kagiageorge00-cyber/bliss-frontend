import 'package:flutter/foundation.dart';
import '../models/employer_model.dart';
import 'api_client.dart';

class AuthService extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  EmployerModel? _currentEmployer;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _authToken;

  // Getters
  EmployerModel? get currentEmployer => _currentEmployer;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get authToken => _authToken;

  /// Initialize auth on app startup
  Future<void> initializeAuth() async {
    _authToken = await _apiClient.readStoredAuthToken();
    if (_authToken != null) {
      await _apiClient.setAuthToken(_authToken!);
      _isAuthenticated = true;
      await _loadEmployerProfile();
    }
  }

  /// Register employer company
  Future<Map<String, dynamic>> registerCompany({
    required String companyName,
    required String businessType,
    required String contactPerson,
    required String position,
    required String email,
    required String phone,
    required String country,
    required String city,
    required String address,
    String? companyRegistrationNumber,
    String? website,
    String? companyLogo,
    required String password,
    required bool termsAccepted,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.registerEmployerCompany(
        companyName: companyName,
        businessType: businessType,
        contactPerson: contactPerson,
        position: position,
        email: email,
        phone: phone,
        country: country,
        city: city,
        address: address,
        companyRegistrationNumber: companyRegistrationNumber,
        website: website,
        companyLogo: companyLogo,
        password: password,
        termsAccepted: termsAccepted,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Registration successful',
          'employerCode': response['employer']?['employerId'] ??
              response['credentials']?['employerId'],
          'tempPassword': response['credentials']?['password'],
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Registration error: $e',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register employer individual
  Future<Map<String, dynamic>> registerIndividual({
    required String fullName,
    required String nationality,
    required String country,
    required String city,
    required String nationalIdPassport,
    required String phone,
    required String email,
    required String occupation,
    required String password,
    required bool termsAccepted,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.registerEmployerIndividual(
        fullName: fullName,
        nationality: nationality,
        country: country,
        city: city,
        nationalIdPassport: nationalIdPassport,
        phone: phone,
        email: email,
        occupation: occupation,
        password: password,
        termsAccepted: termsAccepted,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Registration successful',
          'employerCode': response['employer']?['employerId'] ??
              response['credentials']?['employerId'],
          'tempPassword': response['credentials']?['password'],
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Registration error: $e',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Login employer
  Future<Map<String, dynamic>> login({
    required String employerId,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.loginEmployer(
        employerId: employerId,
        password: password,
      );

      final token = response['token'] ?? response['data']?['token'];
      if (response['success'] == true && token is String && token.isNotEmpty) {
        await _apiClient.setAuthToken(token);
        _authToken = token;
        _isAuthenticated = true;

        // Load employer profile
        await _loadEmployerProfile();

        return {
          'success': true,
          'message': 'Login successful',
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Login error: $e',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load employer profile
  Future<void> _loadEmployerProfile() async {
    try {
      final response = await _apiClient.getEmployerProfile();
      if (response['success'] == true && response['data'] != null) {
        _currentEmployer = EmployerModel.fromJson(response['data']);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading employer profile: $e');
      }
    }
  }

  /// Refresh the authenticated employer profile after a profile or KYC change.
  Future<void> refreshEmployerProfile() => _loadEmployerProfile();

  /// Request password reset
  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.requestPasswordReset(email);

      if (response['success'] == true) {
        return {
          'success': true,
          'message': 'Password reset link sent to your email',
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Request failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset password with token
  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.resetPassword(
        token: token,
        newPassword: newPassword,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'message':
              'Password reset successful. Please login with your new password.',
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Reset failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiClient.clearAuth();
      _currentEmployer = null;
      _isAuthenticated = false;
      _authToken = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update employer profile
  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.updateEmployerProfile(data);

      if (response['success'] == true) {
        _currentEmployer = EmployerModel.fromJson(response['data']);
        notifyListeners();
        return {
          'success': true,
          'message': 'Profile updated successfully',
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Update failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Submit employer KYC details and supporting documents.
  Future<Map<String, dynamic>> submitEmployerKyc(
    Map<String, dynamic> payload,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.submitEmployerKyc(payload);

      if (response['success'] == true) {
        final data = response['data'] ?? response['employer'] ?? payload;
        if (data is Map<String, dynamic>) {
          _currentEmployer = EmployerModel.fromJson(data);
        }
        notifyListeners();
        return {
          'success': true,
          'message': response['message'] ?? 'KYC submitted successfully',
        };
      }

      return {
        'success': false,
        'error': response['error'] ?? 'KYC submission failed',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _apiClient.dispose();
    super.dispose();
  }
}
