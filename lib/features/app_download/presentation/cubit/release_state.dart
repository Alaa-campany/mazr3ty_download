import '../../domain/entities/app_release.dart';

/// UI states for fetching and downloading the latest Mazr3ty release.
sealed class ReleaseState {
  const ReleaseState();
}

final class ReleaseInitial extends ReleaseState {
  const ReleaseInitial();
}

final class ReleaseLoading extends ReleaseState {
  const ReleaseLoading();
}

final class ReleaseEmpty extends ReleaseState {
  const ReleaseEmpty();
}

final class ReleaseError extends ReleaseState {
  const ReleaseError(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReleaseError &&
          runtimeType == other.runtimeType &&
          message == other.message;

  @override
  int get hashCode => message.hashCode;
}

final class ReleaseLoaded extends ReleaseState {
  const ReleaseLoaded({
    required this.release,
    this.isDownloading = false,
    this.feedbackMessage,
    this.isFeedbackError = false,
  });

  final AppRelease release;
  final bool isDownloading;
  final String? feedbackMessage;
  final bool isFeedbackError;

  ReleaseLoaded copyWith({
    AppRelease? release,
    bool? isDownloading,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? isFeedbackError,
  }) {
    return ReleaseLoaded(
      release: release ?? this.release,
      isDownloading: isDownloading ?? this.isDownloading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      isFeedbackError: isFeedbackError ?? this.isFeedbackError,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReleaseLoaded &&
          runtimeType == other.runtimeType &&
          release == other.release &&
          isDownloading == other.isDownloading &&
          feedbackMessage == other.feedbackMessage &&
          isFeedbackError == other.isFeedbackError;

  @override
  int get hashCode => Object.hash(
        release,
        isDownloading,
        feedbackMessage,
        isFeedbackError,
      );
}
