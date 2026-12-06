import '../../../../core/error/api_result.dart';
import '../entities/app_release.dart';
import '../repositories/release_repository.dart';

/// Retrieves the latest Mazr3ty Android release metadata and APK URL.
class GetLatestReleaseUseCase {
  const GetLatestReleaseUseCase(this._repository);

  final ReleaseRepository _repository;

  Future<ApiResult<AppRelease?>> call() {
    return _repository.getLatestRelease();
  }
}
