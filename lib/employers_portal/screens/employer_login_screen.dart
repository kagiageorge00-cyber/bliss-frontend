import 'package:flutter/material.dart';
import 'package:bliss_mobile/branding/bliss_brand.dart';
import '../services/api_client.dart';
import 'registration_type_screen.dart';
import 'simplified_employer_dashboard_screen.dart';
import 'package:bliss_mobile/services/push_opt_in_service.dart';
import 'package:bliss_mobile/services/socket_service.dart';

class EmployerLoginScreen extends StatefulWidget {
  const EmployerLoginScreen({super.key});

  @override
  State<EmployerLoginScreen> createState() => _EmployerLoginScreenState();
}

class _EmployerLoginScreenState extends State<EmployerLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final ApiClient _api = ApiClient();
  bool _loading = false;
  bool _rememberMe = true;
  String _message = '';

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _message = '';
    });

    try {
      final res = await _api.loginEmployer(
        employerId: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (res['success'] == true && res['token'] != null) {
        await _api.setAuthToken(res['token'] as String);
        SocketService().connect(token: res['token'] as String);
        if (!mounted) return;

        final employer = res['employer'];
        final employerId = employer?['employerId']?.toString() ?? '';
        final employerType =
            employer?['employerType']?.toString().toLowerCase();
        final employerNameCandidates = employerType == 'individual'
            ? [
                employer?['fullName'],
                employer?['contactPerson'],
                employer?['companyName'],
              ]
            : [
                employer?['companyName'],
                employer?['contactPerson'],
                employer?['fullName'],
              ];
        final employerName = employerNameCandidates
            .map((value) => value?.toString().trim() ?? '')
            .firstWhere((name) => name.isNotEmpty, orElse: () => 'Employer');
        await PushOptInService.offer(
          context,
          userId: employerId,
          userType: 'employer',
          authToken: res['token'] as String,
        );
        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => SimplifiedEmployerDashboardScreen(
              employerId: employerId,
              employerName: employerName,
              companyName: employer?['companyName']?.toString() ?? '',
            ),
          ),
        );
        return;
      }

      setState(() => _message = res['error'] ?? 'Login failed');
    } catch (e) {
      setState(() => _message = 'Login failed');
    } finally {
      setState(() => _loading = false);
    }

    if (!mounted) return;
  }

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
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 90, 24, 30),
                  child: Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: BlissBrand.primaryGreen
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Icon(
                                Icons.lock_outline,
                                size: 36,
                                color: BlissBrand.primaryGreen,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Welcome back',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Sign in to your Bliss Connect employer account',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                            const SizedBox(height: 24),
                            TextField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Employer ID or Email',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Password',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        onChanged: (value) => setState(
                                            () => _rememberMe = value ?? false),
                                      ),
                                      const Expanded(
                                        child: Text('Remember me',
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Password reset is handled by the backend service.')),
                                  ),
                                  child: const Text('Forgot Password?',
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _login,
                                child: _loading
                                    ? const SizedBox(
                                        height: 16,
                                        width: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Sign In'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const RegistrationTypeScreen(),
                                ),
                              ),
                              child: const Text('Create an employer account'),
                            ),
                            if (_message.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(_message,
                                  style: const TextStyle(color: Colors.red)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
