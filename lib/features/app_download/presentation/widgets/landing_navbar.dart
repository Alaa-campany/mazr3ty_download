import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/max_width_container.dart';
import '../../../../core/widgets/mazr3ty_logo.dart';

/// Clean white top navigation bar with Mazr3ty brand and download anchor link.
class LandingNavbar extends StatelessWidget {
  const LandingNavbar({
    super.key,
    required this.onDownloadLinkTap,
    this.isScrolled = false,
  });

  final VoidCallback onDownloadLinkTap;
  final bool isScrolled;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 520;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.96),
        border: const Border(
          bottom: BorderSide(color: AppColors.borderSubtle),
        ),
        boxShadow: isScrolled
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: MaxWidthContainer(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth >= AppSpacing.tabletBreakpoint ? 32 : 16,
          vertical: 14,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Mazr3tyLogo(
                subtitle: isCompact ? null : AppStrings.navSubtitle,
                iconSize: isCompact ? 38 : 44,
                showLatinName: !isCompact,
              ),
            ),
            const SizedBox(width: 12),
            _NavbarDownloadLink(
              onTap: onDownloadLinkTap,
              compact: isCompact,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavbarDownloadLink extends StatelessWidget {
  const _NavbarDownloadLink({
    required this.onTap,
    required this.compact,
  });

  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondary,
      borderRadius: BorderRadius.circular(AppSpacing.badgeRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.badgeRadius),
        hoverColor: AppColors.primary.withValues(alpha: 0.12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 18,
            vertical: 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.download_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                AppStrings.navDownloadLink,
                style: TextStyle(
                  fontSize: compact ? 13.5 : 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
