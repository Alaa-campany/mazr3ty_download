import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/api_result.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/file_download_service.dart';
import '../../domain/entities/app_release.dart';
import '../../domain/repositories/release_repository.dart';
import '../datasources/release_remote_data_source.dart';

/// Repository implementation mapping Supabase exceptions into typed [Failure]s.
final class ReleaseRepositoryImpl implements ReleaseRepository {
  const ReleaseRepositoryImpl({
    required ReleaseRemoteDataSource? remoteDataSource,
    required AppConfig config,
    required FileDownloadService fileDownloadService,
  })  : _remoteDataSource = remoteDataSource,
        _config = config,
        _fileDownloadService = fileDownloadService;

  final ReleaseRemoteDataSource? _remoteDataSource;
  final AppConfig _config;
  final FileDownloadService _fileDownloadService;

  @override
  Future<ApiResult<AppRelease?>> getLatestRelease() async {
    if (_config.hasUnsafeSecretKey) {
      return const ApiFailure<AppRelease?>(
        ConfigurationFailure(
          'يجب استخدام Publishable Key أو Anon Key فقط في الواجهة الأمامية وليس Secret Key.',
        ),
      );
    }

    if (!_config.isConfigured || _remoteDataSource == null) {
      return const ApiFailure<AppRelease?>(
        ConfigurationFailure(AppStrings.configErrorMessage),
      );
    }

    try {
      final model = await _remoteDataSource.fetchLatestRelease();
      if (model == null) {
        return const ApiSuccess<AppRelease?>(null);
      }

      if (model.versionName.isEmpty) {
        return const ApiFailure<AppRelease?>(
          ServerFailure(AppStrings.serverErrorMessage),
        );
      }

      final downloadUrl = await _remoteDataSource.resolveApkDownloadUrl(model);
      return ApiSuccess<AppRelease?>(
        model.toEntity(downloadUrl: downloadUrl),
      );
    } on StorageException {
      return const ApiFailure<AppRelease?>(
        StorageFailure(AppStrings.storageErrorMessage),
      );
    } on PostgrestException {
      return const ApiFailure<AppRelease?>(
        ServerFailure(AppStrings.serverErrorMessage),
      );
    } on http.ClientException {
      return const ApiFailure<AppRelease?>(
        NetworkFailure(AppStrings.networkErrorMessage),
      );
    } on TimeoutException {
      return const ApiFailure<AppRelease?>(
        NetworkFailure(AppStrings.networkErrorMessage),
      );
    } on FormatException {
      return const ApiFailure<AppRelease?>(
        ServerFailure(AppStrings.serverErrorMessage),
      );
    } catch (_) {
      return const ApiFailure<AppRelease?>(
        UnexpectedFailure(AppStrings.unexpectedErrorMessage),
      );
    }
  }

  @override
  Future<ApiResult<void>> downloadApk(AppRelease release) async {
    try {
      final started = _fileDownloadService.downloadFile(
        url: release.downloadUrl,
        fileName: release.suggestedFileName,
      );
      if (!started) {
        return const ApiFailure<void>(
          DownloadFailure(AppStrings.downloadErrorMessage),
        );
      }
      return const ApiSuccess<void>(null);
    } catch (_) {
      return const ApiFailure<void>(
        DownloadFailure(AppStrings.downloadErrorMessage),
      );
    }
  }
}
