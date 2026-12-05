import 'package:flutter/material.dart';

import '../screens/employer_kyc_screen.dart';
import 'auth_service.dart';

class EmployerKycGuard {
  static Future<bool> ensureApproved(BuildContext context) async {
    final authService = AuthService();
    await authService.initializeAuth();

    if (authService.currentEmployer?.isKycApproved == true) {
      authService.dispose();
      return true;
    }

    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const EmployerKycScreen()),
    );

    await authService.initializeAuth();
    final approved = authService.currentEmployer?.isKycApproved == true;
    authService.dispose();

    if (!approved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Employer KYC approval is required before continuing.'),
        ),
      );
    }
    return approved;
  }
}
