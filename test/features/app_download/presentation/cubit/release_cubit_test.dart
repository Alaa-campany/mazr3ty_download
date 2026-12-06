import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mazr3ty_download/core/constants/app_strings.dart';
import 'package:mazr3ty_download/core/error/api_result.dart';
import 'package:mazr3ty_download/core/error/failure.dart';
import 'package:mazr3ty_download/features/app_download/domain/entities/app_release.dart';
import 'package:mazr3ty_download/features/app_download/domain/usecases/download_apk_use_case.dart';
import 'package:mazr3ty_download/features/app_download/domain/usecases/get_latest_release_use_case.dart';
import 'package:mazr3ty_download/features/app_download/presentation/cubit/release_cubit.dart';
import 'package:mazr3ty_download/features/app_download/presentation/cubit/release_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetLatestReleaseUseCase extends Mock
    implements GetLatestReleaseUseCase {}

class _MockDownloadApkUseCase extends Mock implements DownloadApkUseCase {}

void main() {
  late _MockGetLatestReleaseUseCase getLatestReleaseUseCase;
  late _MockDownloadApkUseCase downloadApkUseCase;

  final sampleRelease = AppRelease(
    id: 'rel-1',
    versionName: '1.3.0',
    buildNumber: 15,
    apkPath: 'mazr3ty-v1.3.0.apk',
    downloadUrl: 'https://demo.supabase.co/storage/v1/object/public/app.apk',
    fileSizeBytes: 24 * 1024 * 1024,
    releaseDate: DateTime(2026, 12, 6),
    releaseNotes: 'دعم متابعة الأعلاف والمصروفات اليومية.',
  );

  setUp(() {
    getLatestReleaseUseCase = _MockGetLatestReleaseUseCase();
    downloadApkUseCase = _MockDownloadApkUseCase();
  });

  ReleaseCubit buildCubit() => ReleaseCubit(
        getLatestReleaseUseCase: getLatestReleaseUseCase,
        downloadApkUseCase: downloadApkUseCase,
      );

  group('ReleaseCubit', () {
    blocTest<ReleaseCubit, ReleaseState>(
      'emits [ReleaseLoading, ReleaseLoaded] when latest release succeeds',
      build: () {
        when(() => getLatestReleaseUseCase())
            .thenAnswer((_) async => ApiSuccess<AppRelease?>(sampleRelease));
        return buildCubit();
      },
      act: (cubit) => cubit.loadLatestRelease(),
      expect: () => [
        const ReleaseLoading(),
        ReleaseLoaded(release: sampleRelease),
      ],
    );

    blocTest<ReleaseCubit, ReleaseState>(
      'emits [ReleaseLoading, ReleaseEmpty] when no release is available',
      build: () {
        when(() => getLatestReleaseUseCase())
            .thenAnswer((_) async => const ApiSuccess<AppRelease?>(null));
        return buildCubit();
      },
      act: (cubit) => cubit.loadLatestRelease(),
      expect: () => [
        const ReleaseLoading(),
        const ReleaseEmpty(),
      ],
    );

    blocTest<ReleaseCubit, ReleaseState>(
      'emits [ReleaseLoading, ReleaseError] when fetching fails with NetworkFailure',
      build: () {
        when(() => getLatestReleaseUseCase()).thenAnswer(
          (_) async => const ApiFailure<AppRelease?>(NetworkFailure()),
        );
        return buildCubit();
      },
      act: (cubit) => cubit.loadLatestRelease(),
      expect: () => [
        const ReleaseLoading(),
        const ReleaseError(AppStrings.networkErrorMessage),
      ],
    );

    blocTest<ReleaseCubit, ReleaseState>(
      'emits downloading then feedback success when downloadLatestApk succeeds',
      build: () {
        when(() => downloadApkUseCase(sampleRelease))
            .thenAnswer((_) async => const ApiSuccess<void>(null));
        return buildCubit();
      },
      seed: () => ReleaseLoaded(release: sampleRelease),
      act: (cubit) => cubit.downloadLatestApk(),
      expect: () => [
        ReleaseLoaded(release: sampleRelease, isDownloading: true),
        ReleaseLoaded(
          release: sampleRelease,
          isDownloading: false,
          feedbackMessage: AppStrings.downloadStartedFeedback,
          isFeedbackError: false,
        ),
      ],
    );

    blocTest<ReleaseCubit, ReleaseState>(
      'emits error feedback when downloadLatestApk fails',
      build: () {
        when(() => downloadApkUseCase(sampleRelease)).thenAnswer(
          (_) async => const ApiFailure<void>(DownloadFailure()),
        );
        return buildCubit();
      },
      seed: () => ReleaseLoaded(release: sampleRelease),
      act: (cubit) => cubit.downloadLatestApk(),
      expect: () => [
        ReleaseLoaded(release: sampleRelease, isDownloading: true),
        ReleaseLoaded(
          release: sampleRelease,
          isDownloading: false,
          feedbackMessage: AppStrings.downloadErrorMessage,
          isFeedbackError: true,
        ),
      ],
    );
  });
}
