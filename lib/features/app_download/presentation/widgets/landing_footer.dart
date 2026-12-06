import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/max_width_container.dart';
import '../../../../core/widgets/mazr3ty_logo.dart';

/// Clean minimal footer with Mazr3ty logo, tagline, and copyright notice.
class LandingFooter extends StatelessWidget {
  const LandingFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= AppSpacing.tabletBreakpoint;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surfaceAlt,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: MaxWidthContainer(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 32 : 20,
          vertical: 32,
        ),
        child: isWide
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Mazr3tyLogo(
                    subtitle: AppStrings.footerTagline,
                    iconSize: 40,
                  ),
                  Text(
                    AppStrings.footerCopyright,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Mazr3tyLogo(
                    subtitle: AppStrings.footerTagline,
                    iconSize: 40,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.footerCopyright,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
      ),
    );
  }
}
