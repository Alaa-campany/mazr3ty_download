import '../../../../core/error/api_result.dart';
import '../entities/app_release.dart';

/// Repository contract for fetching and downloading Mazr3ty app releases.
abstract interface class ReleaseRepository {
  /// Fetches the latest available Android release, or `null` if none exists.
  Future<ApiResult<AppRelease?>> getLatestRelease();

  /// Triggers an actual download of the APK file for [release].
  Future<ApiResult<void>> downloadApk(AppRelease release);
}
