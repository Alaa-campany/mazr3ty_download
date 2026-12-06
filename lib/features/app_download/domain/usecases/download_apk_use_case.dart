import '../../../../core/error/api_result.dart';
import '../../../../core/error/failure.dart';
import '../entities/app_release.dart';
import '../repositories/release_repository.dart';

/// Validates release download readiness and initiates the APK download.
class DownloadApkUseCase {
  const DownloadApkUseCase(this._repository);

  final ReleaseRepository _repository;

  Future<ApiResult<void>> call(AppRelease release) {
    if (release.downloadUrl.trim().isEmpty) {
      return Future.value(
        const ApiFailure<void>(
          StorageFailure('رابط تحميل التطبيق غير متوفر حالياً.'),
        ),
      );
    }
    return _repository.downloadApk(release);
  }
}
