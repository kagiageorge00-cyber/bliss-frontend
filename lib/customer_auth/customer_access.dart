import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class CustomerAccessGate extends StatefulWidget {
  const CustomerAccessGate({super.key, required this.child});

  final Widget child;

  @override
  State<CustomerAccessGate> createState() => _CustomerAccessGateState();
}

class _CustomerAccessGateState extends State<CustomerAccessGate> {
  bool? _authenticated;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final authenticated = await CustomerAccessService().hasCompleteSession();
    if (mounted) setState(() => _authenticated = authenticated);
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_authenticated!) return widget.child;
    return CustomerAccessScreen(
      onAuthenticated: () => setState(() => _authenticated = true),
    );
  }
}

class CustomerAccessService {
  CustomerAccessService({
    FlutterSecureStorage? storage,
    http.Client? client,
    GoogleSignIn? googleSignIn,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _client = client ?? http.Client(),
        _googleSignIn = googleSignIn ??
            GoogleSignIn(
              scopes: const ['email', 'profile'],
              clientId: kIsWeb &&
                      const String.fromEnvironment('GOOGLE_CLIENT_ID')
                          .isNotEmpty
                  ? const String.fromEnvironment('GOOGLE_CLIENT_ID')
                  : null,
              serverClientId:
                  const String.fromEnvironment('GOOGLE_CLIENT_ID').isEmpty
                      ? null
                      : const String.fromEnvironment('GOOGLE_CLIENT_ID'),
            );

  static const _tokenKey = 'customer_auth_token';
  static const _accountKey = 'customer_auth_account';
  static const _termsVersion = '2026-12-02';

  final FlutterSecureStorage _storage;
  final http.Client _client;
  final GoogleSignIn _googleSignIn;

  Uri _uri(String path) => Uri.parse('${AppConfig.backendUrl}$path');

  Future<bool> hasCompleteSession() async {
    final token = await _storage.read(key: _tokenKey);
    final account = await _storage.read(key: _accountKey);
    if (token == null || token.isEmpty || account == null) return false;
    try {
      final decoded = jsonDecode(account);
      return decoded is Map &&
          decoded['profileComplete'] == true &&
          decoded['termsAccepted'] == true &&
          decoded['termsVersion'] == _termsVersion;
    } on FormatException {
      await signOut();
      return false;
    }
  }

  Future<Map<String, dynamic>?> readAccount() async {
    final account = await _storage.read(key: _accountKey);
    if (account == null || account.isEmpty) return null;
    try {
      final decoded = jsonDecode(account);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } on FormatException {
      await signOut();
      return null;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _client.post(
      _uri('/api/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': email.trim(), 'password': password}),
    );
    return _saveResponse(response);
  }

  Future<Map<String, dynamic>> register(
    Map<String, dynamic> profile,
    String password,
  ) async {
    final response = await _client.post(
      _uri('/api/auth/customer/register'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        ...profile,
        'country': profile['location'],
        'password': password,
        'confirmPassword': password,
        'termsVersion': _termsVersion,
      }),
    );
    return _saveResponse(response);
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    final clientId = const String.fromEnvironment('GOOGLE_CLIENT_ID');
    if (clientId.isEmpty) {
      throw StateError(
        'Google sign-in requires a Web OAuth client ID configured with '
        '--dart-define=GOOGLE_CLIENT_ID=your-client-id.',
      );
    }
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw StateError('Google sign-in was cancelled.');
    final idToken = (await googleUser.authentication).idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(
        'Google did not return an ID token. Check the OAuth client configuration.',
      );
    }
    final response = await _client.post(
      _uri('/api/auth/customer/google'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );
    final result = await _saveResponse(response);
    result['googleName'] = googleUser.displayName;
    result['googleEmail'] = googleUser.email;
    return result;
  }

  Future<Map<String, dynamic>> completeProfile(
    Map<String, dynamic> profile,
  ) async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) {
      throw StateError('Sign in before completing your customer profile.');
    }
    final response = await _client.post(
      _uri('/api/auth/customer/complete-profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({...profile, 'termsVersion': _termsVersion}),
    );
    return _saveResponse(response);
  }

  Future<void> signOut() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _accountKey);
    await _googleSignIn.signOut();
  }

  Future<Map<String, dynamic>> _saveResponse(http.Response response) async {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw StateError('The account service returned an invalid response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            'Account request failed.',
      );
    }
    final account = decoded['user'];
    final token = decoded['accessToken'];
    if (account is! Map || token is! String || token.isEmpty) {
      throw StateError('The account service returned incomplete credentials.');
    }
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _accountKey, value: jsonEncode(account));
    return Map<String, dynamic>.from(account);
  }
}

class CustomerAccessScreen extends StatefulWidget {
  const CustomerAccessScreen({super.key, required this.onAuthenticated});

  final VoidCallback onAuthenticated;

  @override
  State<CustomerAccessScreen> createState() => _CustomerAccessScreenState();
}

class _CustomerAccessScreenState extends State<CustomerAccessScreen> {
  static const _services = [
    'Overseas job recruitment and applications',
    'Visa processing and ticketing',
    'Passport and other travel documents',
    'Birth certificate applications',
    'Medical examinations and GAMCA bookings',
    'Invitation letters and work permits',
    'Flights, hotels and holiday packages',
    'Candidate and employer marketplace',
    'Office appointments and customer support',
  ];

  final _service = CustomerAccessService();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _location = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final Set<String> _selectedServices = {};
  bool _registering = false;
  bool _completingProfile = false;
  bool _termsAccepted = false;
  bool _notificationsConsent = false;
  bool _marketingConsent = false;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _restoreIncompleteAccount();
  }

  Future<void> _restoreIncompleteAccount() async {
    final account = await _service.readAccount();
    if (!mounted || account == null || account['profileComplete'] == true) {
      return;
    }
    setState(() {
      _registering = true;
      _completingProfile = true;
      _name.text = account['fullName']?.toString() ?? '';
      _email.text = account['email']?.toString() ?? '';
      _location.text = account['location']?.toString() ?? '';
      _phone.text = account['phone']?.toString() ?? '';
      _whatsapp.text = account['whatsapp']?.toString() ?? '';
      final services = account['services'];
      if (services is List)
        _selectedServices.addAll(services.whereType<String>());
      _termsAccepted = account['termsAccepted'] == true &&
          account['termsVersion'] == CustomerAccessService._termsVersion;
      _notificationsConsent = account['notificationsConsent'] == true;
      _marketingConsent = account['marketingConsent'] == true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Map<String, dynamic> _profile() => {
        'fullName': _name.text.trim(),
        'location': _location.text.trim(),
        'phone': _phone.text.trim(),
        'whatsapp': _whatsapp.text.trim(),
        'email': _email.text.trim(),
        'services': _selectedServices.toList(),
        'termsAccepted': _termsAccepted,
        'notificationsConsent': _notificationsConsent,
        'marketingConsent': _marketingConsent,
      };

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    if (_registering && _selectedServices.isEmpty) {
      setState(() => _error = 'Choose at least one service of interest.');
      return;
    }
    if (_registering && !_termsAccepted) {
      setState(() => _error = 'Please agree to the Terms and Privacy Policy.');
      return;
    }
    if (_registering && !_notificationsConsent) {
      setState(() => _error = 'Please agree to receive service notifications.');
      return;
    }
    if (_registering &&
        !_completingProfile &&
        _password.text != _confirmPassword.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final account = _completingProfile
          ? await _service.completeProfile(_profile())
          : _registering
              ? await _service.register(_profile(), _password.text)
              : await _service.login(_email.text, _password.text);
      if (!mounted) return;
      if (account['profileComplete'] != true) {
        setState(() {
          _registering = true;
          _completingProfile = true;
          _name.text = account['fullName']?.toString() ?? _name.text;
          _email.text = account['email']?.toString() ?? _email.text;
          _location.text = account['location']?.toString() ?? _location.text;
          _phone.text = account['phone']?.toString() ?? _phone.text;
          _whatsapp.text = account['whatsapp']?.toString() ?? _whatsapp.text;
          final services = account['services'];
          if (services is List) {
            _selectedServices
              ..clear()
              ..addAll(services.whereType<String>());
          }
          _termsAccepted = account['termsAccepted'] == true &&
              account['termsVersion'] == CustomerAccessService._termsVersion;
          _notificationsConsent = account['notificationsConsent'] == true;
          _marketingConsent = account['marketingConsent'] == true;
          _error = 'Complete your profile and accept the required policies.';
        });
        return;
      }
      widget.onAuthenticated();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Bad state: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final account = await _service.signInWithGoogle();
      if (!mounted) return;
      if (account['profileComplete'] == true) {
        widget.onAuthenticated();
      } else {
        setState(() {
          _registering = true;
          _completingProfile = true;
          _name.text = account['googleName']?.toString() ??
              account['fullName']?.toString() ??
              '';
          _email.text = account['googleEmail']?.toString() ??
              account['email']?.toString() ??
              '';
          _location.text = account['location']?.toString() ?? '';
          _phone.text = account['phone']?.toString() ?? '';
          _whatsapp.text = account['whatsapp']?.toString() ?? '';
          final services = account['services'];
          if (services is List) {
            _selectedServices
              ..clear()
              ..addAll(services.whereType<String>());
          }
          _termsAccepted = account['termsAccepted'] == true &&
              account['termsVersion'] == CustomerAccessService._termsVersion;
          _notificationsConsent = account['notificationsConsent'] == true;
          _marketingConsent = account['marketingConsent'] == true;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Bad state: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showPolicies(int index) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerPoliciesScreen(initialTab: index),
      ),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final completing = _registering && _completingProfile;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(Icons.chat_bubble_outline, size: 46),
                        const SizedBox(height: 12),
                        Text(
                          completing
                              ? 'Complete your customer profile'
                              : _registering
                                  ? 'Create your Bliss Connect account'
                                  : 'Sign in to Bliss Connect',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Create an account to connect with Bliss Connect and access our services.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        if (_registering) ...[
                          _field(_name, 'Full name', validator: _required),
                          _field(_location, 'Location (city and country)',
                              validator: _required),
                          _field(_phone, 'Mobile number',
                              validator: _required,
                              keyboard: TextInputType.phone),
                          _field(_whatsapp, 'WhatsApp number',
                              validator: _required,
                              keyboard: TextInputType.phone),
                        ],
                        _field(_email, 'Email address', validator: (value) {
                          if (value == null ||
                              !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                  .hasMatch(value.trim())) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        }, keyboard: TextInputType.emailAddress),
                        if (!_completingProfile) ...[
                          _field(
                            _password,
                            'Password',
                            obscure: true,
                            validator: (value) {
                              if (value == null ||
                                  value.isEmpty ||
                                  (_registering && value.length < 10)) {
                                return _registering
                                    ? 'Use at least 10 characters'
                                    : 'Enter your password';
                              }
                              if (_registering &&
                                  (!RegExp(r'[A-Z]').hasMatch(value) ||
                                      !RegExp(r'[a-z]').hasMatch(value) ||
                                      !RegExp(r'[0-9]').hasMatch(value) ||
                                      !RegExp(r'[^A-Za-z0-9]')
                                          .hasMatch(value))) {
                                return 'Include uppercase, lowercase, number and symbol';
                              }
                              return null;
                            },
                          ),
                          if (_registering)
                            _field(
                              _confirmPassword,
                              'Confirm password',
                              obscure: true,
                              validator: (value) => value != _password.text
                                  ? 'Passwords do not match'
                                  : null,
                            ),
                        ],
                        if (_registering) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Services you are interested in',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          ..._services.map(
                            (service) => CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(service),
                              value: _selectedServices.contains(service),
                              onChanged: (selected) => setState(() {
                                if (selected == true) {
                                  _selectedServices.add(service);
                                } else {
                                  _selectedServices.remove(service);
                                }
                              }),
                            ),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _termsAccepted,
                            onChanged: (value) =>
                                setState(() => _termsAccepted = value == true),
                            title: Wrap(
                              children: [
                                const Text('I agree to the '),
                                _link('Terms of Use', 0),
                                const Text(' and '),
                                _link('Privacy Policy', 1),
                              ],
                            ),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _notificationsConsent,
                            onChanged: (value) => setState(
                              () => _notificationsConsent = value == true,
                            ),
                            title: Wrap(
                              children: [
                                const Text('I agree to receive service '),
                                _link('notifications', 2),
                                const Text(' about my requests and account.'),
                              ],
                            ),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _marketingConsent,
                            onChanged: (value) => setState(
                              () => _marketingConsent = value == true,
                            ),
                            title: const Text(
                              'I would like to receive optional offers and marketing messages.',
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _loading ? null : _submit,
                          child: _loading
                              ? const CircularProgressIndicator()
                              : Text(
                                  completing
                                      ? 'Save profile'
                                      : _registering
                                          ? 'Create account'
                                          : 'Sign in',
                                ),
                        ),
                        if (!_completingProfile) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _loading ? null : _googleSignIn,
                            icon: const Icon(Icons.g_mobiledata, size: 28),
                            label: const Text('Continue with Google'),
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              _registering = !_registering;
                              _error = null;
                            }),
                            child: Text(
                              _registering
                                  ? 'Already have an account? Sign in'
                                  : 'New to Bliss Connect? Create an account',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    bool obscure = false,
    TextInputType? keyboard,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscure,
          keyboardType: keyboard,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      );

  Widget _link(String text, int index) => InkWell(
        onTap: () => _showPolicies(index),
        child: Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
        ),
      );
}

class CustomerPoliciesScreen extends StatefulWidget {
  const CustomerPoliciesScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<CustomerPoliciesScreen> createState() => _CustomerPoliciesScreenState();
}

class _CustomerPoliciesScreenState extends State<CustomerPoliciesScreen>
    with SingleTickerProviderStateMixin {
  static const _documents = [
    ('Terms of Use', 'bliss_app/assets/legal/terms_of_use.md'),
    ('Privacy Policy', 'bliss_app/assets/legal/privacy_policy.md'),
    ('Notifications', 'bliss_app/assets/legal/communications_policy.md'),
  ];
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(
      length: _documents.length,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, _documents.length - 1).toInt(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Terms and policies'),
          bottom: TabBar(
            controller: _controller,
            isScrollable: true,
            tabs: _documents.map((document) => Tab(text: document.$1)).toList(),
          ),
        ),
        body: TabBarView(
          controller: _controller,
          children: _documents
              .map(
                (document) => FutureBuilder<String>(
                  future:
                      DefaultAssetBundle.of(context).loadString(document.$2),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                          child: Text('Could not load ${document.$1}.'));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return SelectionArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Text(snapshot.data!,
                            style: const TextStyle(height: 1.55)),
                      ),
                    );
                  },
                ),
              )
              .toList(),
        ),
      );
}
