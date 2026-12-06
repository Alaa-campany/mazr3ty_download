import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/max_width_container.dart';

/// Four core Mazr3ty app feature cards arranged in a responsive grid.
class FeaturesSection extends StatelessWidget {
  const FeaturesSection({super.key});

  static const List<_FeatureItem> _features = [
    _FeatureItem(
      icon: Icons.receipt_long_rounded,
      title: AppStrings.featureExpensesTitle,
      description: AppStrings.featureExpensesDesc,
    ),
    _FeatureItem(
      icon: Icons.inventory_2_rounded,
      title: AppStrings.featureFeedTitle,
      description: AppStrings.featureFeedDesc,
    ),
    _FeatureItem(
      icon: Icons.analytics_rounded,
      title: AppStrings.featureReportsTitle,
      description: AppStrings.featureReportsDesc,
    ),
    _FeatureItem(
      icon: Icons.account_balance_wallet_rounded,
      title: AppStrings.featureAccountsTitle,
      description: AppStrings.featureAccountsDesc,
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
              AppStrings.featuresTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Text(
                AppStrings.featuresSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 40),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 960
                    ? 4
                    : (constraints.maxWidth >= 560 ? 2 : 1);
                const spacing = 20.0;
                final itemWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                        columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: _features
                      .map(
                        (item) => SizedBox(
                          width: itemWidth,
                          child: _FeatureCard(item: item),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class _FeatureCard extends StatefulWidget {
  const _FeatureCard({required this.item});

  final _FeatureItem item;

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(
            color: _isHovered
                ? AppColors.primary.withValues(alpha: 0.4)
                : AppColors.borderSubtle,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: _isHovered ? 24 : 14,
              offset: Offset(0, _isHovered ? 10 : 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                widget.item.icon,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.item.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              widget.item.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
