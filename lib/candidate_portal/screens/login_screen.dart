import 'package:flutter/material.dart';
import 'package:bliss_mobile/branding/bliss_brand.dart';
import 'package:bliss_mobile/candidate_portal/auth/candidate_auth_service.dart';
import 'package:bliss_mobile/candidate_portal/screens/candidate_portal_shell.dart';
import 'package:bliss_mobile/candidate_portal/services/api_service.dart';
import 'package:bliss_mobile/services/push_opt_in_service.dart';

const _loginPanelColor = Color(0xFF08110E);
const _loginFieldColor = Color(0xFF142820);
const _loginAccentColor = Color(0xFF4CAF80);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ApiService.login(
          _idController.text.trim(), _passwordController.text);
      if (!mounted) return;
      await PushOptInService.offer(
        context,
        userId: CandidateAuthService.instance.currentCandidateId ??
            _idController.text.trim(),
        userType: 'candidate',
        authToken: ApiService.authToken,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CandidatePortalShell()),
      );
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlissBrand.primaryGreen,
      body: Container(
        decoration: BlissBrand.authPageDecoration.copyWith(
          borderRadius: BorderRadius.zero,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              BlissBrand.authBackButton(context),
              Positioned(
                top: 72,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: const Icon(
                        Icons.work_history_rounded,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Bliss Connect',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Candidate portal sign in',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 154, 24, 30),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _loginPanelColor,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 18,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Welcome back',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Access your candidate dashboard and track your journey.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.white54),
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _idController,
                              style: const TextStyle(color: Colors.white),
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                hintText: 'Unique Code',
                                isDense: true,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 14),
                                prefixIcon: Icon(
                                  Icons.badge_outlined,
                                  color: _loginAccentColor,
                                ),
                                filled: true,
                                fillColor: _loginFieldColor,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(12)),
                                  borderSide:
                                      BorderSide(color: Color(0xFF59645E)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(12)),
                                  borderSide: BorderSide(
                                    color: _loginAccentColor,
                                    width: 1.5,
                                  ),
                                ),
                                hintStyle: TextStyle(color: Colors.white70),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _passwordController,
                              style: const TextStyle(color: Colors.white),
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) {
                                if (!_loading) _submit();
                              },
                              decoration: const InputDecoration(
                                hintText: 'Bliss Password',
                                isDense: true,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 14),
                                prefixIcon: Icon(
                                  Icons.lock_outline,
                                  color: _loginAccentColor,
                                ),
                                filled: true,
                                fillColor: _loginFieldColor,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(12)),
                                  borderSide:
                                      BorderSide(color: Color(0xFF59645E)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(12)),
                                  borderSide: BorderSide(
                                    color: _loginAccentColor,
                                    width: 1.5,
                                  ),
                                ),
                                hintStyle: TextStyle(color: Colors.white70),
                              ),
                              obscureText: true,
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(_error!,
                                  style: const TextStyle(
                                      color: Color(0xFFFF8A80))),
                            ],
                            const SizedBox(height: 20),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                backgroundColor: _loginAccentColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _loading ? null : _submit,
                              child: _loading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Sign in'),
                            ),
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
