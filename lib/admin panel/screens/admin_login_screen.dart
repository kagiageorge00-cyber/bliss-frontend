import 'package:flutter/material.dart';
import 'package:bliss_mobile/branding/bliss_brand.dart';
import 'package:bliss_mobile/config/app_config.dart';
import '../auth/admin_auth_service.dart';
import 'package:bliss_mobile/services/push_opt_in_service.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'Super Administrator';
  bool _loading = false;
  String? _error;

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
                  padding: const EdgeInsets.fromLTRB(24, 80, 24, 30),
                  child: Card(
                    elevation: 10,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: SizedBox(
                        width: 420,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Bliss Connect Admin',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text(
                                'Enterprise command center for the entire ecosystem',
                                style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 20),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedRole,
                              decoration: const InputDecoration(
                                  labelText: 'Select role'),
                              items: AdminAuthService.instance
                                  .getRoleOptions()
                                  .map((role) => DropdownMenuItem(
                                      value: role, child: Text(role)))
                                  .toList(),
                              onChanged: (value) => setState(
                                  () => _selectedRole = value ?? _selectedRole),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Admin username',
                                hintText: 'boss',
                              ),
                              keyboardType: TextInputType.text,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _passwordController,
                              decoration:
                                  const InputDecoration(labelText: 'Password'),
                              obscureText: true,
                            ),
                            const SizedBox(height: 16),
                            if (AppConfig.hasBossDevCredentials) ...[
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _emailController.text =
                                          AppConfig.bossDevUsername;
                                      _passwordController.text =
                                          AppConfig.bossDevPassword;
                                    });
                                  },
                                  child: const Text('Autofill (dev)'),
                                ),
                              ),
                            ],
                            if (_error != null) ...[
                              Text(_error!,
                                  style: const TextStyle(color: Colors.red)),
                              const SizedBox(height: 8),
                            ],
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _submit,
                                child: _loading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white)
                                    : const Text('Access Admin Panel'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                                'Contact your system administrator for valid login credentials.',
                                style: Theme.of(context).textTheme.bodySmall),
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

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final ok = await AdminAuthService.instance.login(
      username: _emailController.text,
      password: _passwordController.text,
      role: _selectedRole,
    );
    if (!mounted) return;
    if (ok) {
      await PushOptInService.offer(
        context,
        userId: _emailController.text.trim().toLowerCase(),
        userType: 'admin',
        authToken: AdminAuthService.instance.authToken,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/admin/dashboard-shell');
    } else {
      setState(() =>
          _error = 'Unable to sign in with the supplied admin credentials.');
    }
    setState(() => _loading = false);
  }
}
