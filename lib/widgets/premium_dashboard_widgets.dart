import 'package:flutter/material.dart';
import '../theme.dart';

/// Premium Dashboard Card - High-end card design with gradient and shadow
class PremiumDashboardCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool useGradient;
  final List<Color>? gradientColors;
  final Color? backgroundColor;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  const PremiumDashboardCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.useGradient = false,
    this.gradientColors,
    this.backgroundColor,
    this.borderRadius = 20,
    this.boxShadow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: useGradient
          ? LinearGradient(
              colors: gradientColors ??
                  [
                    BrandColors.green.withOpacity(0.95),
                    BrandColors.blue.withOpacity(0.85),
                  ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
      color: !useGradient
          ? (backgroundColor ?? Theme.of(context).colorScheme.surface)
          : null,
      boxShadow: boxShadow ??
          [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
    );

    final content = Container(
      decoration: decoration,
      padding: padding,
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}

/// Premium Stat Card - Display key metrics in premium style
class PremiumStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool showTrendIndicator;
  final double? trendPercentage;
  final VoidCallback? onTap;

  const PremiumStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor,
    this.backgroundColor,
    this.showTrendIndicator = false,
    this.trendPercentage,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = iconColor ?? BrandColors.green;

    return GestureDetector(
      onTap: onTap,
      child: PremiumDashboardCard(
        backgroundColor: backgroundColor ?? theme.colorScheme.surface,
        useGradient: false,
        borderRadius: 18,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                if (showTrendIndicator && trendPercentage != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: (trendPercentage! > 0 ? Colors.green : Colors.red)
                          .withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${trendPercentage! > 0 ? '+' : ''}${trendPercentage!.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: trendPercentage! > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium Hero Section - Large welcome/intro card with gradient
class PremiumHeroSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Color? accentColor;
  final bool useGradient;

  const PremiumHeroSection({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.accentColor,
    this.useGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 440;
        final textContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Colors.white.withOpacity(0.92),
                height: 1.6,
              ),
            ),
          ],
        );

        return PremiumDashboardCard(
          useGradient: useGradient,
          gradientColors: [
            accentColor ?? BrandColors.green.withOpacity(0.95),
            (accentColor ?? BrandColors.green).withOpacity(0.7),
          ],
          padding: EdgeInsets.all(compact ? 20 : 28),
          borderRadius: 28,
          boxShadow: [
            BoxShadow(
              color: (accentColor ?? BrandColors.green).withOpacity(0.3),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
          child: compact && trailing != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: trailing!,
                    ),
                    const SizedBox(height: 12),
                    textContent,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: textContent),
                    if (trailing != null) ...[
                      const SizedBox(width: 24),
                      trailing!,
                    ],
                  ],
                ),
        );
      },
    );
  }
}

/// Premium Section Header - Stylized section title with optional action
class PremiumSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onViewAll;
  final IconData? icon;

  const PremiumSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onViewAll,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 22,
                      color: BrandColors.green,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (onViewAll != null)
          GestureDetector(
            onTap: onViewAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: BrandColors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: BrandColors.green,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: BrandColors.green,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Premium Data Grid - Display multiple stats in grid with premium styling
class PremiumDataGrid extends StatelessWidget {
  final List<PremiumStatCard> children;
  final int crossAxisCount;
  final double spacing;
  final double childAspectRatio;

  const PremiumDataGrid({
    super.key,
    required this.children,
    this.crossAxisCount = 2,
    this.spacing = 16,
    this.childAspectRatio = 1,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      childAspectRatio: childAspectRatio,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: children,
    );
  }
}

/// Premium List Item - Premium styled list item for data display
class PremiumListItem extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final bool showDivider;

  const PremiumListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.backgroundColor,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: backgroundColor ?? theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outlineVariant,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 16),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 0),
            child: Divider(
              color: theme.colorScheme.outlineVariant,
              height: 0,
            ),
          ),
      ],
    );
  }
}

/// Premium Feature Card - Highlight important features or actions
class PremiumFeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool isHighlighted;

  const PremiumFeatureCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.iconColor,
    this.backgroundColor,
    this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = iconColor ?? BrandColors.green;

    return GestureDetector(
      onTap: onTap,
      child: PremiumDashboardCard(
        backgroundColor: backgroundColor ?? theme.colorScheme.surface,
        useGradient: isHighlighted,
        gradientColors: isHighlighted
            ? [
                BrandColors.green.withOpacity(0.95),
                BrandColors.blue.withOpacity(0.85),
              ]
            : null,
        borderRadius: 16,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isHighlighted
                    ? Colors.white.withOpacity(0.25)
                    : accentColor.withOpacity(0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: isHighlighted ? Colors.white : accentColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color:
                    isHighlighted ? Colors.white : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: isHighlighted
                    ? Colors.white.withOpacity(0.9)
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium Action Button - High-end button styling
class PremiumActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isOutlined;
  final double? width;
  final double? height;

  const PremiumActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.isOutlined = false,
    this.width,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              color: isOutlined
                  ? Colors.transparent
                  : (backgroundColor ?? BrandColors.green),
              border: isOutlined
                  ? Border.all(
                      color: backgroundColor ?? BrandColors.green,
                      width: 2,
                    )
                  : null,
              borderRadius: BorderRadius.circular(14),
              boxShadow: isOutlined
                  ? null
                  : [
                      BoxShadow(
                        color: (backgroundColor ?? BrandColors.green)
                            .withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    color: foregroundColor ??
                        (isOutlined ? BrandColors.green : Colors.white),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: foregroundColor ??
                        (isOutlined ? BrandColors.green : Colors.white),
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

/// Premium Badge - Display status or tags with premium styling
class PremiumBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;

  const PremiumBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor ?? BrandColors.green.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 14,
              color: textColor ?? BrandColors.green,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor ?? BrandColors.green,
            ),
          ),
        ],
      ),
    );
  }
}

/// Premium Loading Shimmer - Premium skeleton loading state
class PremiumShimmerLoader extends StatelessWidget {
  final double height;
  final double width;
  final double borderRadius;

  const PremiumShimmerLoader({
    super.key,
    this.height = 20,
    this.width = double.infinity,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Premium Dashboard Layout - Main layout wrapper with premium styling
class PremiumDashboardLayout extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget body;
  final Color? accentColor;
  final List<Widget>? actions;
  final Widget? appBarTrailing;

  const PremiumDashboardLayout({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.accentColor,
    this.actions,
    this.appBarTrailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        actions: actions,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: body,
      ),
    );
  }
}
