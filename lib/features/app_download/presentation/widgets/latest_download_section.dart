import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/file_size_formatter.dart';
import '../../../../core/utils/release_date_formatter.dart';
import '../../../../core/widgets/max_width_container.dart';
import '../../../../core/widgets/primary_download_button.dart';
import '../../domain/entities/app_release.dart';
import '../cubit/release_cubit.dart';
import '../cubit/release_state.dart';

/// Visually prominent download card driven dynamically by [ReleaseCubit].
class LatestDownloadSection extends StatelessWidget {
  const LatestDownloadSection({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final verticalPadding = screenWidth >= AppSpacing.tabletBreakpoint
        ? AppSpacing.sectionVertical
        : AppSpacing.sectionVerticalMobile;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.secondarySoft, AppColors.secondary],
        ),
      ),
      child: MaxWidthContainer(
        maxWidth: 940,
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth >= AppSpacing.tabletBreakpoint ? 32 : 20,
          vertical: verticalPadding,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.10),
                blurRadius: 32,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _DownloadCardHeader(),
                Padding(
                  padding: EdgeInsets.all(
                    screenWidth >= AppSpacing.tabletBreakpoint ? 32 : 22,
                  ),
                  child: BlocBuilder<ReleaseCubit, ReleaseState>(
                    builder: (context, state) {
                      return switch (state) {
                        ReleaseInitial() ||
                        ReleaseLoading() =>
                          const _LoadingReleaseView(),
                        ReleaseEmpty() => _EmptyReleaseView(
                            onRetry: () =>
                                context.read<ReleaseCubit>().loadLatestRelease(),
                          ),
                        ReleaseError(:final message) => _ErrorReleaseView(
                            message: message,
                            onRetry: () =>
                                context.read<ReleaseCubit>().loadLatestRelease(),
                          ),
                        ReleaseLoaded() => _LoadedReleaseView(
                            state: state,
                            onDownload: () =>
                                context.read<ReleaseCubit>().downloadLatestApk(),
                          ),
                      };
                    },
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

class _DownloadCardHeader extends StatelessWidget {
  const _DownloadCardHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.android_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              AppStrings.downloadCardTitle,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingReleaseView extends StatelessWidget {
  const _LoadingReleaseView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            AppStrings.loadingReleaseTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.loadingReleaseSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _EmptyReleaseView extends StatelessWidget {
  const _EmptyReleaseView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.emptyReleaseTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(
              AppStrings.emptyReleaseSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 19),
            label: const Text(AppStrings.retryButton),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorReleaseView extends StatelessWidget {
  const _ErrorReleaseView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.errorText,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 19),
            label: const Text(AppStrings.retryButton),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadedReleaseView extends StatelessWidget {
  const _LoadedReleaseView({
    required this.state,
    required this.onDownload,
  });

  final ReleaseLoaded state;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final release = state.release;
    final formattedSize = FileSizeFormatter.format(
      bytes: release.fileSizeBytes,
      rawLabel: release.fileSizeLabel,
    );
    final formattedDate = ReleaseDateFormatter.format(release.releaseDate);
    final notes = (release.releaseNotes?.trim().isNotEmpty ?? false)
        ? release.releaseNotes!.trim()
        : AppStrings.noReleaseNotes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReleaseMetadataGrid(
          release: release,
          formattedSize: formattedSize,
          formattedDate: formattedDate,
        ),
        const SizedBox(height: 22),
        _ReleaseNotesBox(notes: notes),
        const SizedBox(height: 26),
        PrimaryDownloadButton(
          label: state.isDownloading
              ? AppStrings.downloadingCta
              : AppStrings.downloadNowCta,
          icon: Icons.download_rounded,
          isLoading: state.isDownloading,
          fullWidth: true,
          height: 58,
          onPressed: onDownload,
        ),
        if (state.feedbackMessage != null) ...[
          const SizedBox(height: 14),
          _DownloadFeedbackBanner(
            message: state.feedbackMessage!,
            isError: state.isFeedbackError,
          ),
        ],
      ],
    );
  }
}

class _ReleaseMetadataGrid extends StatelessWidget {
  const _ReleaseMetadataGrid({
    required this.release,
    required this.formattedSize,
    required this.formattedDate,
  });

  final AppRelease release;
  final String formattedSize;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    final items = [
      _MetaSpec(
        icon: Icons.tag_rounded,
        label: AppStrings.versionLabel,
        value: release.versionName,
      ),
      _MetaSpec(
        icon: Icons.build_circle_outlined,
        label: AppStrings.buildLabel,
        value: '${release.buildNumber}',
      ),
      const _MetaSpec(
        icon: Icons.phone_android_rounded,
        label: AppStrings.platformLabel,
        value: AppStrings.platformValue,
      ),
      const _MetaSpec(
        icon: Icons.insert_drive_file_outlined,
        label: AppStrings.formatLabel,
        value: AppStrings.formatValue,
      ),
      _MetaSpec(
        icon: Icons.sd_storage_outlined,
        label: AppStrings.fileSizeLabel,
        value: formattedSize,
      ),
      _MetaSpec(
        icon: Icons.calendar_today_rounded,
        label: AppStrings.releaseDateLabel,
        value: formattedDate,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640
            ? 3
            : (constraints.maxWidth >= 380 ? 2 : 1);
        const spacing = 12.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map(
                (spec) => SizedBox(
                  width: itemWidth,
                  child: _MetadataTile(spec: spec),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _MetaSpec {
  const _MetaSpec({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

class _MetadataTile extends StatelessWidget {
  const _MetadataTile({required this.spec});

  final _MetaSpec spec;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(spec.icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spec.label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  spec.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReleaseNotesBox extends StatelessWidget {
  const _ReleaseNotesBox({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.notes_rounded,
                size: 19,
                color: AppColors.primary,
              ),
              SizedBox(width: 8),
              Text(
                AppStrings.releaseNotesLabel,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notes,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  height: 1.75,
                ),
          ),
        ],
      ),
    );
  }
}

class _DownloadFeedbackBanner extends StatelessWidget {
  const _DownloadFeedbackBanner({
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final bgColor = isError ? AppColors.errorBg : AppColors.secondary;
    final fgColor = isError ? AppColors.errorText : AppColors.primaryDark;
    final icon =
        isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: fgColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
