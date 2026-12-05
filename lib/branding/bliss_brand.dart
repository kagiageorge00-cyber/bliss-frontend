import 'package:flutter/material.dart';

/// BLISS PREMIUM BRANDING
///
/// This file defines the premium, trustworthy brand identity for Bliss Connect.
/// Includes colors, typography, spacing, shadows, and styling constants.

class BlissBrand {
  // ==================== PREMIUM COLOR PALETTE ====================

  // Primary Brand Colors (Premium Green)
  static const Color primaryGreen = Color(0xFF4FAE7B); // Main brand green
  static const Color primaryGreenDark =
      Color(0xFF2E8B6F); // Darker for contrast
  static const Color primaryGreenLight = Color(0xFF7DCEAE); // Lighter variation

  // Secondary Colors (Trusted Blue)
  static const Color secondaryBlue =
      Color(0xFF1E5A96); // Deep, trustworthy blue
  static const Color secondaryBlueDark = Color(0xFF0D3B6D); // Very deep blue
  static const Color secondaryBlueLight = Color(0xFF4A7CBC); // Lighter blue

  // Accent Colors
  static const Color accentGold = Color(0xFFD4AF37); // Premium gold accent
  static const Color accentSilver = Color(0xFFC0C0C0); // Silver accent

  // Status Colors
  static const Color successColor = Color(0xFF10B981); // Success/approved green
  static const Color warningColor = Color(0xFFF59E0B); // Warning amber
  static const Color errorColor = Color(0xFFEF4444); // Error red
  static const Color infoColor = Color(0xFF3B82F6); // Info blue

  // Neutral Colors
  static const Color darkGray = Color(0xFF1F2937); // Very dark gray
  static const Color mediumGray = Color(0xFF6B7280); // Medium gray
  static const Color lightGray = Color(0xFFF3F4F6); // Light gray background
  static const Color whiteColor = Color(0xFFFFFFFF); // Pure white

  // Premium Overlay Colors
  static const Color premiumOverlay =
      Color(0xFF0D2147); // Dark blue overlay for premium feel

  // ==================== SHADOW & ELEVATION ====================

  static const BoxShadow elevatedShadow = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 12,
    offset: Offset(0, 4),
  );

  static const BoxShadow premiumShadow = BoxShadow(
    color: Color(0x2D000000),
    blurRadius: 20,
    offset: Offset(0, 8),
  );

  static const BoxShadow subtleShadow = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 6,
    offset: Offset(0, 2),
  );

  static List<BoxShadow> get hoverShadow => [
        const BoxShadow(
          color: Color(0x2D000000),
          blurRadius: 24,
          offset: Offset(0, 12),
        )
      ];

  // ==================== SPACING CONSTANTS ====================

  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 12.0;
  static const double spacingLG = 16.0;
  static const double spacingXL = 24.0;
  static const double spacingXXL = 32.0;

  // ==================== BORDER RADIUS ====================

  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;

  // ==================== TYPOGRAPHY ====================

  static const FontWeight fontWeightRegular = FontWeight.w400;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightBold = FontWeight.w700;
  static const FontWeight fontWeightExtraBold = FontWeight.w800;

  // Premium Heading Styles
  static TextStyle get heading1Premium => const TextStyle(
        fontSize: 42,
        fontWeight: fontWeightExtraBold,
        color: darkGray,
        letterSpacing: -0.5,
      );

  static TextStyle get heading2Premium => const TextStyle(
        fontSize: 32,
        fontWeight: fontWeightBold,
        color: darkGray,
        letterSpacing: -0.3,
      );

  static TextStyle get heading3Premium => const TextStyle(
        fontSize: 26,
        fontWeight: fontWeightBold,
        color: darkGray,
      );

  static TextStyle get heading4Premium => const TextStyle(
        fontSize: 22,
        fontWeight: fontWeightSemiBold,
        color: darkGray,
      );

  // Premium Body Styles
  static TextStyle get bodyLargePremium => const TextStyle(
        fontSize: 16,
        fontWeight: fontWeightRegular,
        color: darkGray,
        height: 1.5,
      );

  static TextStyle get bodyMediumPremium => const TextStyle(
        fontSize: 14,
        fontWeight: fontWeightRegular,
        color: mediumGray,
        height: 1.5,
      );

  static TextStyle get bodySmallPremium => const TextStyle(
        fontSize: 12,
        fontWeight: fontWeightRegular,
        color: mediumGray,
        height: 1.4,
      );

  // Premium Label Styles
  static TextStyle get labelLargePremium => const TextStyle(
        fontSize: 14,
        fontWeight: fontWeightSemiBold,
        color: whiteColor,
        letterSpacing: 0.5,
      );

  static TextStyle get labelMediumPremium => const TextStyle(
        fontSize: 12,
        fontWeight: fontWeightSemiBold,
        color: whiteColor,
        letterSpacing: 0.3,
      );

  // ==================== BUTTON STYLES ====================

  static ButtonStyle get premiumButtonStyle => ElevatedButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: whiteColor,
        padding: const EdgeInsets.symmetric(
          horizontal: spacingXL,
          vertical: spacingMD,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMD),
        ),
        elevation: 4,
        shadowColor: primaryGreen.withOpacity(0.4),
      );

  static ButtonStyle get premiumButtonOutlineStyle => OutlinedButton.styleFrom(
        foregroundColor: primaryGreen,
        side: const BorderSide(
          color: primaryGreen,
          width: 2,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: spacingXL,
          vertical: spacingMD,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMD),
        ),
      );

  // ==================== GRADIENT DEFINITIONS ====================

  static LinearGradient get premiumGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          primaryGreen,
          primaryGreenDark.withOpacity(0.8),
        ],
      );

  static LinearGradient get authGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          primaryGreen,
          secondaryBlue.withOpacity(0.96),
          secondaryBlueDark,
        ],
      );

  static BoxDecoration get authPageDecoration => BoxDecoration(
        gradient: authGradient,
      );

  static Widget authBackButton(
    BuildContext context, {
    VoidCallback? onPressed,
    IconData icon = Icons.arrow_back_ios_new_rounded,
    Color color = Colors.white,
  }) {
    return Positioned(
      top: 18,
      left: 18,
      child: Material(
        color: Colors.white.withOpacity(0.12),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed ??
              () async {
                final didPop = await Navigator.maybePop(context);
                if (!didPop && context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/home', (route) => false);
                }
              },
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
      ),
    );
  }

  static LinearGradient get premiumBluGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          secondaryBlue,
          secondaryBlueDark,
        ],
      );

  static LinearGradient get trustGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          secondaryBlue.withOpacity(0.95),
          secondaryBlueDark,
        ],
      );

  // ==================== TRUST BADGE STYLES ====================

  static Map<String, dynamic> get verifiedBadgeStyle => {
        'backgroundColor': successColor.withOpacity(0.1),
        'borderColor': successColor,
        'textColor': successColor,
        'icon': Icons.verified_rounded,
      };

  static Map<String, dynamic> get trustedCompanyBadgeStyle => {
        'backgroundColor': primaryGreen.withOpacity(0.1),
        'borderColor': primaryGreen,
        'textColor': primaryGreen,
        'icon': Icons.shield_rounded,
      };

  static Map<String, dynamic> get certifiedBadgeStyle => {
        'backgroundColor': accentGold.withOpacity(0.1),
        'borderColor': accentGold,
        'textColor': Color(0xFFB8860B),
        'icon': Icons.star_rounded,
      };

  // ==================== CARD STYLES ====================

  static BoxDecoration get premiumCardDecoration => BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(radiusLG),
        boxShadow: [elevatedShadow],
        border: Border.all(
          color: lightGray,
          width: 1,
        ),
      );

  static BoxDecoration get premiumCardHoverDecoration => BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(radiusLG),
        boxShadow: hoverShadow,
        border: Border.all(
          color: primaryGreen.withOpacity(0.2),
          width: 1.5,
        ),
      );

  // ==================== HEADER STYLES ====================

  static BoxDecoration get premiumHeaderDecoration => BoxDecoration(
        gradient: premiumGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(radiusXL),
          bottomRight: Radius.circular(radiusXL),
        ),
        boxShadow: [premiumShadow],
      );

  // ==================== PREMIUM ICONS ====================

  static const IconData verifiedIcon = Icons.verified_rounded;
  static const IconData shieldIcon = Icons.shield_rounded;
  static const IconData starIcon = Icons.star_rounded;
  static const IconData lockIcon = Icons.lock_rounded;
  static const IconData checkCircleIcon = Icons.check_circle_rounded;
  static const IconData warningIcon = Icons.warning_rounded;

  // ==================== ANIMATION DURATION ====================

  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
}

/// Helper function for premium card styling
BoxDecoration buildPremiumCardDecoration({
  bool isHovering = false,
  Color? accentColor,
}) {
  return BoxDecoration(
    color: BlissBrand.whiteColor,
    borderRadius: BorderRadius.circular(BlissBrand.radiusLG),
    boxShadow:
        isHovering ? BlissBrand.hoverShadow : [BlissBrand.elevatedShadow],
    border: Border.all(
      color: accentColor?.withOpacity(0.2) ?? BlissBrand.lightGray,
      width: isHovering ? 1.5 : 1,
    ),
  );
}

/// Helper function for trust badge
Widget buildTrustBadge({
  required String label,
  required Map<String, dynamic> badgeStyle,
  double fontSize = 11,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: BlissBrand.spacingMD,
      vertical: BlissBrand.spacingSM,
    ),
    decoration: BoxDecoration(
      color: badgeStyle['backgroundColor'] as Color,
      border: Border.all(
        color: badgeStyle['borderColor'] as Color,
        width: 1,
      ),
      borderRadius: BorderRadius.circular(BlissBrand.radiusSM),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          badgeStyle['icon'] as IconData,
          size: 14,
          color: badgeStyle['textColor'] as Color,
        ),
        const SizedBox(width: BlissBrand.spacingSM),
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: BlissBrand.fontWeightSemiBold,
            color: badgeStyle['textColor'] as Color,
          ),
        ),
      ],
    ),
  );
}

/// Helper function for premium section header
Widget buildPremiumSectionHeader({
  required String title,
  String? subtitle,
  bool showDivider = true,
  EdgeInsets padding = const EdgeInsets.all(BlissBrand.spacingLG),
}) {
  return Padding(
    padding: padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: BlissBrand.heading4Premium,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: BlissBrand.spacingSM),
          Text(
            subtitle,
            style: BlissBrand.bodyMediumPremium,
          ),
        ],
        if (showDivider) ...[
          const SizedBox(height: BlissBrand.spacingLG),
          Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: BlissBrand.premiumGradient,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ],
    ),
  );
}
