import 'package:flutter/material.dart';
import '../../branding/bliss_brand.dart';
import 'employer_registration_screen.dart';

class RegistrationTypeScreen extends StatelessWidget {
  final bool navigateToInterviewAfterRegister;

  const RegistrationTypeScreen({
    super.key,
    this.navigateToInterviewAfterRegister = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlissBrand.primaryGreen,
      body: Container(
        decoration: BlissBrand.authPageDecoration,
        child: SafeArea(
          child: Stack(
            children: [
              BlissBrand.authBackButton(context),
              Padding(
                padding: const EdgeInsets.all(BlissBrand.spacingXL),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Logo/Header
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: BlissBrand.whiteColor,
                        borderRadius:
                            BorderRadius.circular(BlissBrand.radiusMD),
                        boxShadow: [BlissBrand.elevatedShadow],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.business_center,
                          size: 44,
                          color: BlissBrand.primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: BlissBrand.spacingXXL),
                    // Title
                    Text(
                      'Welcome to Bliss Connect',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: BlissBrand.whiteColor,
                                fontWeight: BlissBrand.fontWeightBold,
                                letterSpacing: -0.3,
                              ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: BlissBrand.spacingMD),
                    Text(
                      'Employer Portal',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: BlissBrand.whiteColor.withOpacity(0.88),
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: BlissBrand.spacingMD),
                    Text(
                      'Find, hire, and manage your global workforce seamlessly',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: BlissBrand.whiteColor.withOpacity(0.88),
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: BlissBrand.spacingXXL),
                    // Registration Type Options
                    Text(
                      'Choose Registration Type:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: BlissBrand.whiteColor,
                            fontWeight: BlissBrand.fontWeightBold,
                          ),
                    ),
                    const SizedBox(height: BlissBrand.spacingXL),
                    // Company Registration Option
                    _buildRegistrationOption(
                      context: context,
                      title: 'Company / Business Employer',
                      description:
                          'For organizations hiring multiple candidates',
                      icon: Icons.business,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmployerRegistrationScreen(
                            registrationType: 'company',
                            navigateToInterviewAfterRegister:
                                navigateToInterviewAfterRegister,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Individual Registration Option
                    _buildRegistrationOption(
                      context: context,
                      title: 'Family / Household Employer',
                      description:
                          'For families and households hiring domestic staff',
                      icon: Icons.person,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmployerRegistrationScreen(
                            registrationType: 'individual',
                            navigateToInterviewAfterRegister:
                                navigateToInterviewAfterRegister,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Login Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: BlissBrand.whiteColor.withOpacity(0.88),
                              ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            'Login',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: BlissBrand.whiteColor,
                                  fontWeight: BlissBrand.fontWeightBold,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRegistrationOption({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(BlissBrand.spacingLG),
        decoration: BoxDecoration(
          color: BlissBrand.whiteColor,
          borderRadius: BorderRadius.circular(BlissBrand.radiusMD),
          boxShadow: [BlissBrand.elevatedShadow],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(BlissBrand.spacingMD),
              decoration: BoxDecoration(
                color: BlissBrand.primaryGreen.withOpacity(0.12),
                borderRadius: BorderRadius.circular(BlissBrand.radiusSM),
              ),
              child: Icon(
                icon,
                color: BlissBrand.primaryGreen,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: BlissBrand.fontWeightBold,
                        ),
                  ),
                  const SizedBox(height: BlissBrand.spacingSM),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: BlissBrand.mediumGray,
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: BlissBrand.primaryGreen,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
