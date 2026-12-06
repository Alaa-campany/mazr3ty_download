import 'package:flutter_test/flutter_test.dart';
import 'package:mazr3ty_download/core/error/api_result.dart';
import 'package:mazr3ty_download/core/error/failure.dart';
import 'package:mazr3ty_download/features/app_download/domain/entities/app_release.dart';
import 'package:mazr3ty_download/features/app_download/domain/repositories/release_repository.dart';
import 'package:mazr3ty_download/features/app_download/domain/usecases/download_apk_use_case.dart';
import 'package:mazr3ty_download/features/app_download/domain/usecases/get_latest_release_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockReleaseRepository extends Mock implements ReleaseRepository {}

void main() {
  late _MockReleaseRepository repository;
  late GetLatestReleaseUseCase getLatestReleaseUseCase;
  late DownloadApkUseCase downloadApkUseCase;

  const sampleRelease = AppRelease(
    id: 'rel-1',
    versionName: '1.0.0',
    buildNumber: 1,
    apkPath: 'mazr3ty.apk',
    downloadUrl: 'https://example.com/mazr3ty.apk',
  );

  setUp(() {
    repository = _MockReleaseRepository();
    getLatestReleaseUseCase = GetLatestReleaseUseCase(repository);
    downloadApkUseCase = DownloadApkUseCase(repository);
  });

  test('GetLatestReleaseUseCase delegates to repository', () async {
    when(() => repository.getLatestRelease())
        .thenAnswer((_) async => const ApiSuccess<AppRelease?>(sampleRelease));

    final result = await getLatestReleaseUseCase();

    expect(result, const ApiSuccess<AppRelease?>(sampleRelease));
    verify(() => repository.getLatestRelease()).called(1);
  });

  test('DownloadApkUseCase rejects empty downloadUrl with StorageFailure',
      () async {
    const emptyUrlRelease = AppRelease(
      id: 'rel-2',
      versionName: '1.0.0',
      buildNumber: 1,
      apkPath: '',
      downloadUrl: '   ',
    );

    final result = await downloadApkUseCase(emptyUrlRelease);

    expect(result, isA<ApiFailure<void>>());
    expect((result as ApiFailure).error, isA<StorageFailure>());
    verifyNever(() => repository.downloadApk(emptyUrlRelease));
  });

  test('DownloadApkUseCase delegates valid release to repository', () async {
    when(() => repository.downloadApk(sampleRelease))
        .thenAnswer((_) async => const ApiSuccess<void>(null));

    final result = await downloadApkUseCase(sampleRelease);

    expect(result, isA<ApiSuccess<void>>());
    verify(() => repository.downloadApk(sampleRelease)).called(1);
  });
}
