import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/bliss_button.dart';
import '../widgets/bliss_text_field.dart';
import 'registration_success_screen.dart';

class EmployerRegistrationScreen extends StatefulWidget {
  final String registrationType; // 'company' or 'individual'
  final bool navigateToInterviewAfterRegister;

  const EmployerRegistrationScreen({
    super.key,
    required this.registrationType,
    this.navigateToInterviewAfterRegister = false,
  });

  @override
  State<EmployerRegistrationScreen> createState() =>
      _EmployerRegistrationScreenState();
}

class _EmployerRegistrationScreenState
    extends State<EmployerRegistrationScreen> {
  final _step1FormKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  // Company Registration
  final _companyNameController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _positionController = TextEditingController();

  // Individual Registration
  final _fullNameController = TextEditingController();
  final _nationalityController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _occupationController = TextEditingController();

  // Common fields
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _websiteController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _termsAccepted = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _authService.dispose();
    _companyNameController.dispose();
    _registrationNumberController.dispose();
    _businessTypeController.dispose();
    _contactPersonController.dispose();
    _positionController.dispose();
    _fullNameController.dispose();
    _nationalityController.dispose();
    _nationalIdController.dispose();
    _occupationController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _websiteController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (!_step1FormKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept terms and conditions')),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    Map<String, dynamic> result;

    if (widget.registrationType == 'company') {
      result = await _authService.registerCompany(
        companyName: _companyNameController.text,
        businessType: _businessTypeController.text.trim().isEmpty
            ? 'Other'
            : _businessTypeController.text,
        contactPerson: _contactPersonController.text.isEmpty
            ? _companyNameController.text
            : _contactPersonController.text,
        position: _positionController.text.trim().isEmpty
            ? 'Owner'
            : _positionController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        country: _countryController.text,
        city: _cityController.text,
        address: _addressController.text,
        companyRegistrationNumber: _registrationNumberController.text,
        website: _websiteController.text,
        password: _passwordController.text,
        termsAccepted: _termsAccepted,
      );
    } else {
      result = await _authService.registerIndividual(
        fullName: _fullNameController.text,
        nationality: _nationalityController.text.isEmpty
            ? _countryController.text
            : _nationalityController.text,
        country: _countryController.text,
        city: _cityController.text,
        nationalIdPassport: _nationalIdController.text.trim().isEmpty
            ? 'Pending KYC'
            : _nationalIdController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        occupation: _occupationController.text.trim().isEmpty
            ? 'Employer'
            : _occupationController.text,
        password: _passwordController.text,
        termsAccepted: _termsAccepted,
      );
    }

    if (result['success'] == true) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => RegistrationSuccessScreen(
              employerCode: result['employerCode'],
              tempPassword: result['tempPassword'],
              registrationType: widget.registrationType,
              navigateToInterviewAfterRegister:
                  widget.navigateToInterviewAfterRegister,
            ),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['error'] ?? 'Registration failed')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildFastRegistration(),
    );
  }

  Widget _buildFastRegistration() {
    final isCompany = widget.registrationType == 'company';
    return Form(
      key: _step1FormKey,
      child: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Quick Employer Registration',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Create your account now. KYC documents can be submitted after registration.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                if (isCompany) ...[
                  BlissTextField(
                    label: 'Company / Business Name',
                    controller: _companyNameController,
                    required: true,
                    validator: (value) =>
                        value?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                ] else ...[
                  BlissTextField(
                    label: 'Full Name',
                    controller: _fullNameController,
                    required: true,
                    validator: (value) =>
                        value?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                ],
                const SizedBox(height: 16),
                BlissTextField(
                  label: 'Email Address',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  required: true,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) return 'Required';
                    if (!value!.contains('@') || !value.contains('.')) {
                      return 'Invalid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                BlissTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  required: true,
                  validator: (value) =>
                      value?.trim().isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                BlissTextField(
                  label: 'Country',
                  controller: _countryController,
                  required: true,
                  validator: (value) =>
                      value?.trim().isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                BlissTextField(
                  label: 'Password',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  required: true,
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Required';
                    if (value!.length < 8) return 'Minimum 8 characters';
                    return null;
                  },
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: 16),
                BlissTextField(
                  label: 'Confirm Password',
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirm,
                  required: true,
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                const SizedBox(height: 20),
                CheckboxListTile(
                  value: _termsAccepted,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                      'I accept the Terms & Conditions and Privacy Policy'),
                  onChanged: (value) =>
                      setState(() => _termsAccepted = value ?? false),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: BlissButton(
                    label: 'Create Employer Account',
                    onPressed: _submitRegistration,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
