import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/max_width_container.dart';

/// Three-step Android APK installation guide with source permission note.
class HowToInstallSection extends StatelessWidget {
  const HowToInstallSection({super.key});

  static const List<_InstallStepData> _steps = [
    _InstallStepData(
      number: '1',
      icon: Icons.touch_app_rounded,
      text: AppStrings.installStep1,
    ),
    _InstallStepData(
      number: '2',
      icon: Icons.folder_open_rounded,
      text: AppStrings.installStep2,
    ),
    _InstallStepData(
      number: '3',
      icon: Icons.install_mobile_rounded,
      text: AppStrings.installStep3,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final verticalPadding = screenWidth >= AppSpacing.tabletBreakpoint
        ? AppSpacing.sectionVertical
        : AppSpacing.sectionVerticalMobile;

    return Container(
      width: double.infinity,
      color: AppColors.background,
      child: MaxWidthContainer(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth >= AppSpacing.tabletBreakpoint ? 32 : 20,
          vertical: verticalPadding,
        ),
        child: Column(
          children: [
            Text(
              AppStrings.installTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                AppStrings.installSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 38),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 760 ? 3 : 1;
                const spacing = 20.0;
                final cardWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                        columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: _steps
                      .map(
                        (step) => SizedBox(
                          width: cardWidth,
                          child: _InstallStepCard(step: step),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 28),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.warningBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.warningText,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.installPermissionNote,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.warningText,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstallStepData {
  const _InstallStepData({
    required this.number,
    required this.icon,
    required this.text,
  });

  final String number;
  final IconData icon;
  final String text;
}

class _InstallStepCard extends StatelessWidget {
  const _InstallStepCard({required this.step});

  final _InstallStepData step;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  step.number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(
                step.icon,
                color: AppColors.primary.withValues(alpha: 0.75),
                size: 26,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            step.text,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
