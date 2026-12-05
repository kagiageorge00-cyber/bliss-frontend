import 'package:flutter/material.dart';
import 'package:bliss_mobile/widgets/logo.dart';

// Import individual screens
import 'passport_menu_screen.dart';
import 'birth_certificate_screen.dart';
import 'medical_menu_screen.dart';
import 'invitation_letter_application_screen.dart';
import 'work_permit_application_screen.dart';
import 'package:bliss_mobile/theme.dart';

class TravelDocumentsScreen extends StatelessWidget {
  const TravelDocumentsScreen({super.key});

  Widget _buildCard({
    required BuildContext ctx,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color.withOpacity(0.95), color.withOpacity(0.75)]),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themePrimary = BrandColors.blue;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Logo(height: 120, width: 120),
            SizedBox(width: 12),
            Text('Travel Documents'),
          ],
        ),
        centerTitle: true,
        backgroundColor: themePrimary,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [themePrimary, themePrimary.withOpacity(0.8)]),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Fast. Secure. Reliable.', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('Apply for passports, medicals, birth certificates and more — all in one place.', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // decorative logo on the right
                  const SizedBox(width: 120, height: 120, child: Logo(height: 120, width: 120)),
                ],
              ),
            ),

            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Choose a service to apply for', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      children: [
                        _buildCard(
                          ctx: context,
                          icon: Icons.badge_outlined,
                          title: 'Passport',
                          subtitle: 'Apply / Push',
                          color: Theme.of(context).colorScheme.secondary,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PassportMenuScreen())),
                        ),
                        _buildCard(
                          ctx: context,
                          icon: Icons.file_copy_outlined,
                          title: 'Birth Certificate',
                          subtitle: 'KES 7,000 / 3,000',
                          color: const Color(0xFFF59E0B),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BirthCertificateScreen())),
                        ),
                        _buildCard(
                          ctx: context,
                          icon: Icons.medical_services_outlined,
                          title: 'Medical',
                          subtitle: 'Normal / GAMCA',
                          color: BrandColors.green,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicalMenuScreen())),
                        ),
                        _buildCard(
                          ctx: context,
                          icon: Icons.mail_outline,
                          title: 'Invitation Letter',
                          subtitle: 'Upload & Track',
                          color: const BrandColors.blue,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InvitationLetterApplicationScreen())),
                        ),
                        _buildCard(
                          ctx: context,
                          icon: Icons.work_outline,
                          title: 'Work Permit',
                          subtitle: 'Upload & Track',
                          color: const BrandColors.blue,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkPermitApplicationScreen())),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Helpful tips
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: BrandColors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                      Text('Tips for a smooth application', style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text('- Ensure documents are clear and legible.'),
                      Text('- Allow up to 5 business days for processing.'),
                    ]),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

