import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/failure.dart';
import '../../domain/usecases/download_apk_use_case.dart';
import '../../domain/usecases/get_latest_release_use_case.dart';
import 'release_state.dart';

/// Manages fetching the latest Android release and triggering APK downloads.
final class ReleaseCubit extends Cubit<ReleaseState> {
  ReleaseCubit({
    required GetLatestReleaseUseCase getLatestReleaseUseCase,
    required DownloadApkUseCase downloadApkUseCase,
  })  : _getLatestReleaseUseCase = getLatestReleaseUseCase,
        _downloadApkUseCase = downloadApkUseCase,
        super(const ReleaseInitial());

  final GetLatestReleaseUseCase _getLatestReleaseUseCase;
  final DownloadApkUseCase _downloadApkUseCase;

  /// Loads the latest release metadata from Supabase via the domain use case.
  Future<void> loadLatestRelease() async {
    emit(const ReleaseLoading());

    final result = await _getLatestReleaseUseCase();
    if (isClosed) {
      return;
    }

    result.when(
      success: (release) {
        if (release == null) {
          emit(const ReleaseEmpty());
        } else {
          emit(ReleaseLoaded(release: release));
        }
      },
      failure: (failure) {
        emit(ReleaseError(_mapFailureMessage(failure)));
      },
    );
  }

  /// Initiates downloading the currently loaded APK release.
  Future<void> downloadLatestApk() async {
    final currentState = state;
    if (currentState is! ReleaseLoaded || currentState.isDownloading) {
      return;
    }

    emit(
      currentState.copyWith(
        isDownloading: true,
        clearFeedback: true,
        isFeedbackError: false,
      ),
    );

    final result = await _downloadApkUseCase(currentState.release);
    if (isClosed) {
      return;
    }

    result.when(
      success: (_) {
        emit(
          currentState.copyWith(
            isDownloading: false,
            feedbackMessage: AppStrings.downloadStartedFeedback,
            isFeedbackError: false,
          ),
        );
      },
      failure: (failure) {
        emit(
          currentState.copyWith(
            isDownloading: false,
            feedbackMessage: _mapFailureMessage(failure),
            isFeedbackError: true,
          ),
        );
      },
    );
  }

  String _mapFailureMessage(Failure failure) {
    return switch (failure) {
      NetworkFailure() => AppStrings.networkErrorMessage,
      ServerFailure() => AppStrings.serverErrorMessage,
      StorageFailure() => AppStrings.storageErrorMessage,
      ConfigurationFailure() => AppStrings.configErrorMessage,
      DownloadFailure() => AppStrings.downloadErrorMessage,
      UnexpectedFailure() => AppStrings.unexpectedErrorMessage,
    };
  }
}
