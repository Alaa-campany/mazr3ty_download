import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

/// Reusable Mazr3ty brand emblem combining agricultural and aquaculture motifs.
class Mazr3tyLogo extends StatelessWidget {
  const Mazr3tyLogo({
    super.key,
    this.subtitle,
    this.iconSize = 44,
    this.darkBackground = false,
    this.showLatinName = true,
  });

  final String? subtitle;
  final double iconSize;
  final bool darkBackground;
  final bool showLatinName;

  @override
  Widget build(BuildContext context) {
    final titleColor = darkBackground ? Colors.white : AppColors.textPrimary;
    final subtitleColor =
        darkBackground ? Colors.white70 : AppColors.textSecondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [AppColors.primaryLight, AppColors.primaryDark],
            ),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: iconSize * 0.18,
                right: iconSize * 0.18,
                child: Icon(
                  Icons.eco_rounded,
                  color: Colors.white,
                  size: iconSize * 0.44,
                ),
              ),
              Positioned(
                bottom: iconSize * 0.16,
                left: iconSize * 0.18,
                child: Icon(
                  Icons.water_rounded,
                  color: AppColors.secondary,
                  size: iconSize * 0.42,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      AppStrings.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (showLatinName) ...[
                    const SizedBox(width: 6),
                    Text(
                      AppStrings.appNameLatin,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: darkBackground
                            ? AppColors.secondary
                            : AppColors.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: subtitleColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
