import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/max_width_container.dart';
import '../../../../core/widgets/primary_download_button.dart';
import '../cubit/release_cubit.dart';
import '../cubit/release_state.dart';
import 'phone_dashboard_mockup.dart';

/// Above-the-fold Hero section with Arabic headline, Android CTA, and mockup.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onScrollToDownloadSection});

  final VoidCallback onScrollToDownloadSection;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= AppSpacing.desktopBreakpoint;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            AppColors.secondarySoft,
            AppColors.secondary,
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _FarmWaterBackdropPainter()),
            ),
          ),
          MaxWidthContainer(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth >= AppSpacing.tabletBreakpoint ? 32 : 20,
              vertical: isDesktop ? 72 : 44,
            ),
            child:
                isDesktop
                    ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _HeroCopyAndCta(
                            isCentered: false,
                            onScrollToDownloadSection:
                                onScrollToDownloadSection,
                          ),
                        ),
                        const SizedBox(width: 48),
                         const Expanded(flex: 5, child: PhoneDashboardMockup()),
                      ],
                    )
                    : Column(
                      children: [
                        _HeroCopyAndCta(
                          isCentered: true,
                          onScrollToDownloadSection: onScrollToDownloadSection,
                        ),
                        const SizedBox(height: 44),
                        const PhoneDashboardMockup(),
                      ],
                    ),
          ),
        ],
      ),
    );
  }
}

class _HeroCopyAndCta extends StatelessWidget {
  const _HeroCopyAndCta({
    required this.isCentered,
    required this.onScrollToDownloadSection,
  });

  final bool isCentered;
  final VoidCallback onScrollToDownloadSection;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final titleFontSize =
        screenWidth >= AppSpacing.desktopBreakpoint
            ? 42.0
            : (screenWidth >= AppSpacing.tabletBreakpoint ? 34.0 : 28.0);

    return Column(
      crossAxisAlignment:
          isCentered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppSpacing.badgeRadius),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco_rounded, size: 17, color: AppColors.primary),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppStrings.heroBadge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          AppStrings.heroTitle,
          textAlign: isCentered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.32,
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            AppStrings.heroSubtitle,
            textAlign: isCentered ? TextAlign.center : TextAlign.start,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: screenWidth >= AppSpacing.tabletBreakpoint ? 18 : 16,
            ),
          ),
        ),
        const SizedBox(height: 30),
        BlocBuilder<ReleaseCubit, ReleaseState>(
          builder: (context, state) {
            final isLoaded = state is ReleaseLoaded;
            final isDownloading = state is ReleaseLoaded && state.isDownloading;
            final isLoading = state is ReleaseLoading;

            return Wrap(
              alignment:
                  isCentered ? WrapAlignment.center : WrapAlignment.start,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              runSpacing: 12,
              children: [
                PrimaryDownloadButton(
                  label:
                      isDownloading
                          ? AppStrings.downloadingCta
                          : AppStrings.heroDownloadCta,
                  icon: Icons.android_rounded,
                  isLoading: isLoading || isDownloading,
                  onPressed:
                      isLoaded
                          ? () {
                            context.read<ReleaseCubit>().downloadLatestApk();
                            onScrollToDownloadSection();
                          }
                          : null,
                ),
                if (state is ReleaseLoaded)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'الإصدار ${state.release.versionName}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  )
                else if (state is ReleaseError || state is ReleaseEmpty)
                  TextButton.icon(
                    onPressed: onScrollToDownloadSection,
                    icon: const Icon(Icons.info_outline_rounded, size: 18),
                    label: const Text(AppStrings.navDownloadLink),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              size: 17,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                AppStrings.heroSafeNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Subtle water-ripple and botanical arc backdrop for agriculture & fish-farming identity.
class _FarmWaterBackdropPainter extends CustomPainter {
  const _FarmWaterBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ripplePaint =
        Paint()
          ..color = AppColors.primary.withValues(alpha: 0.055)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;

    final center = Offset(size.width * 0.16, size.height * 0.78);
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, 64.0 * i, ripplePaint);
    }

    final wavePaint =
        Paint()
          ..color = AppColors.waterAccent.withValues(alpha: 0.05)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    final path = Path();
    final baseY = size.height * 0.88;
    path.moveTo(0, baseY);
    for (double x = 0; x <= size.width; x += 24) {
      final y = baseY + math.sin((x / size.width) * math.pi * 4) * 14;
      path.lineTo(x, y);
    }
    canvas.drawPath(path, wavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
