import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mazr3ty_download/core/config/app_config.dart';
import 'package:mazr3ty_download/core/error/api_result.dart';
import 'package:mazr3ty_download/core/error/failure.dart';
import 'package:mazr3ty_download/core/services/file_download_service.dart';
import 'package:mazr3ty_download/features/app_download/data/datasources/release_remote_data_source.dart';
import 'package:mazr3ty_download/features/app_download/data/models/app_release_model.dart';
import 'package:mazr3ty_download/features/app_download/data/repositories/release_repository_impl.dart';
import 'package:mazr3ty_download/features/app_download/domain/entities/app_release.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockRemoteDataSource extends Mock implements ReleaseRemoteDataSource {}

class _MockFileDownloadService extends Mock implements FileDownloadService {}

void main() {
  late _MockRemoteDataSource remoteDataSource;
  late _MockFileDownloadService fileDownloadService;

  const configured = AppConfig(
    supabaseUrl: 'https://demo.supabase.co',
    supabasePublishableKey: 'demo-publishable-key',
  );

  const sampleModel = AppReleaseModel(
    id: '1',
    versionName: '1.0.0',
    buildNumber: 1,
    apkPath: 'mazr3ty-v1.0.0.apk',
    fileSizeBytes: 24000000,
    releaseNotes: 'إصدار أولي',
  );

  setUpAll(() {
    registerFallbackValue(sampleModel);
  });

  setUp(() {
    remoteDataSource = _MockRemoteDataSource();
    fileDownloadService = _MockFileDownloadService();
  });

  group('ReleaseRepositoryImpl.getLatestRelease', () {
    test('returns ConfigurationFailure when Supabase config is missing',
        () async {
      final repo = ReleaseRepositoryImpl(
        remoteDataSource: null,
        config: const AppConfig(supabaseUrl: '', supabasePublishableKey: ''),
        fileDownloadService: fileDownloadService,
      );

      final result = await repo.getLatestRelease();

      expect(result, isA<ApiFailure<AppRelease?>>());
      expect((result as ApiFailure).error, isA<ConfigurationFailure>());
    });

    test('returns ApiSuccess(null) when no release exists in table', () async {
      when(() => remoteDataSource.fetchLatestRelease())
          .thenAnswer((_) async => null);

      final repo = ReleaseRepositoryImpl(
        remoteDataSource: remoteDataSource,
        config: configured,
        fileDownloadService: fileDownloadService,
      );

      final result = await repo.getLatestRelease();

      expect(result, const ApiSuccess<AppRelease?>(null));
    });

    test('returns AppRelease with resolved Storage downloadUrl', () async {
      const expectedUrl =
          'https://demo.supabase.co/storage/v1/object/public/app-releases/mazr3ty-v1.0.0.apk';

      when(() => remoteDataSource.fetchLatestRelease())
          .thenAnswer((_) async => sampleModel);
      when(() => remoteDataSource.resolveApkDownloadUrl(sampleModel))
          .thenAnswer((_) async => expectedUrl);

      final repo = ReleaseRepositoryImpl(
        remoteDataSource: remoteDataSource,
        config: configured,
        fileDownloadService: fileDownloadService,
      );

      final result = await repo.getLatestRelease();

      expect(result, isA<ApiSuccess<AppRelease?>>());
      final release = (result as ApiSuccess<AppRelease?>).data;
      expect(release?.versionName, '1.0.0');
      expect(release?.downloadUrl, expectedUrl);
    });

    test('maps PostgrestException to ServerFailure', () async {
      when(() => remoteDataSource.fetchLatestRelease())
          .thenThrow(const PostgrestException(message: 'DB error'));

      final repo = ReleaseRepositoryImpl(
        remoteDataSource: remoteDataSource,
        config: configured,
        fileDownloadService: fileDownloadService,
      );

      final result = await repo.getLatestRelease();

      expect((result as ApiFailure).error, isA<ServerFailure>());
    });

    test('maps StorageException to StorageFailure', () async {
      when(() => remoteDataSource.fetchLatestRelease())
          .thenAnswer((_) async => sampleModel);
      when(() => remoteDataSource.resolveApkDownloadUrl(sampleModel))
          .thenThrow(const StorageException('Object not found'));

      final repo = ReleaseRepositoryImpl(
        remoteDataSource: remoteDataSource,
        config: configured,
        fileDownloadService: fileDownloadService,
      );

      final result = await repo.getLatestRelease();

      expect((result as ApiFailure).error, isA<StorageFailure>());
    });

    test('maps ClientException and TimeoutException to NetworkFailure',
        () async {
      when(() => remoteDataSource.fetchLatestRelease())
          .thenThrow(http.ClientException('Network down'));

      final repo = ReleaseRepositoryImpl(
        remoteDataSource: remoteDataSource,
        config: configured,
        fileDownloadService: fileDownloadService,
      );

      final clientResult = await repo.getLatestRelease();
      expect((clientResult as ApiFailure).error, isA<NetworkFailure>());

      when(() => remoteDataSource.fetchLatestRelease())
          .thenThrow(TimeoutException('Timed out'));

      final timeoutResult = await repo.getLatestRelease();
      expect((timeoutResult as ApiFailure).error, isA<NetworkFailure>());
    });
  });

  group('ReleaseRepositoryImpl.downloadApk', () {
    const entity = AppRelease(
      id: '1',
      versionName: '1.0.0',
      buildNumber: 1,
      apkPath: 'mazr3ty-v1.0.0.apk',
      downloadUrl: 'https://demo.supabase.co/storage/v1/object/public/app.apk',
    );

    test('returns ApiSuccess when browser download succeeds', () async {
      when(
        () => fileDownloadService.downloadFile(
          url: entity.downloadUrl,
          fileName: entity.suggestedFileName,
        ),
      ).thenReturn(true);

      final repo = ReleaseRepositoryImpl(
        remoteDataSource: remoteDataSource,
        config: configured,
        fileDownloadService: fileDownloadService,
      );

      final result = await repo.downloadApk(entity);

      expect(result, isA<ApiSuccess<void>>());
    });

    test('returns DownloadFailure when browser download cannot start',
        () async {
      when(
        () => fileDownloadService.downloadFile(
          url: entity.downloadUrl,
          fileName: entity.suggestedFileName,
        ),
      ).thenReturn(false);

      final repo = ReleaseRepositoryImpl(
        remoteDataSource: remoteDataSource,
        config: configured,
        fileDownloadService: fileDownloadService,
      );

      final result = await repo.downloadApk(entity);

      expect((result as ApiFailure).error, isA<DownloadFailure>());
    });
  });
}
