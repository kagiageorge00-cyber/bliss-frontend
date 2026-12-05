import 'package:flutter/material.dart';
import 'package:bliss_mobile/branding/bliss_brand.dart';
import 'package:bliss_mobile/staff_portal/screens/staff_portal_shell_screen.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/services/push_opt_in_service.dart';

class StaffSignInScreen extends StatefulWidget {
  const StaffSignInScreen({super.key});

  @override
  State<StaffSignInScreen> createState() => _StaffSignInScreenState();
}

class _StaffSignInScreenState extends State<StaffSignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final response = await StaffApiService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      if (response.success) {
        await PushOptInService.offer(
          context,
          userId: _emailController.text.trim().toLowerCase(),
          userType: 'staff',
        );
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const StaffPortalShellScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
                  padding: const EdgeInsets.fromLTRB(24, 82, 24, 30),
                  child: Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Bliss Connect',
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: BrandColors.green)),
                              const SizedBox(height: 8),
                              const Text('Staff Portal Sign In',
                                  style:
                                      TextStyle(fontSize: 18, color: Colors.black54)),
                              const SizedBox(height: 24),
                              TextFormField(
                                controller: _emailController,
                                decoration: const InputDecoration(
                                    labelText: 'Email', border: OutlineInputBorder()),
                                validator: (value) =>
                                    value != null && value.contains('@')
                                        ? null
                                        : 'Enter a valid email',
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                    labelText: 'Password',
                                    border: OutlineInputBorder()),
                                validator: (value) =>
                                    value != null && value.isNotEmpty
                                        ? null
                                        : 'Enter password',
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: BrandColors.green,
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 16)),
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2, color: Colors.white))
                                      : const Text('Sign In',
                                          style: TextStyle(
                                              fontSize: 16, color: Colors.white)),
                                ),
                              ),
                            ],
                          ),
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

class StaffPortalDashboardScreen extends StatelessWidget {
  const StaffPortalDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staff Portal Dashboard')),
      body: FutureBuilder<StaffDashboardResponse>(
        future: StaffApiService.fetchDashboard(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('Unable to load dashboard'));
          }
          final dashboard = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bliss Connect Operations Center',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    _statCard('Online Users',
                        dashboard.data.totalOnlineUsers?.toString() ?? '—'),
                    _statCard(
                        'Active Chats', dashboard.data.activeChats?.toString() ?? '—'),
                    _statCard('Unread Messages',
                        dashboard.data.unreadMessages?.toString() ?? '—'),
                    _statCard('Pending Interviews',
                        dashboard.data.pendingInterviews?.toString() ?? '—'),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Live Announcements',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...dashboard.data.announcements
                    .map((item) => Card(child: ListTile(title: Text(item)))),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: BrandColors.green)),
            const SizedBox(height: 6),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
