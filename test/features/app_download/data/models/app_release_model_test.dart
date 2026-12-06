import 'package:flutter_test/flutter_test.dart';
import 'package:mazr3ty_download/features/app_download/data/models/app_release_model.dart';

void main() {
  group('AppReleaseModel', () {
    test('parses standard app_releases columns accurately', () {
      final model = AppReleaseModel.fromJson({
        'id': 'rel-1',
        'version_name': '1.2.0',
        'build_number': 12,
        'apk_path': 'releases/mazr3ty-1.2.0.apk',
        'file_size_bytes': 26214400,
        'release_date': '2026-12-06T10:00:00Z',
        'release_notes': 'تحسين متابعة الأعلاف',
      });

      expect(model.id, 'rel-1');
      expect(model.versionName, '1.2.0');
      expect(model.buildNumber, 12);
      expect(model.apkPath, 'releases/mazr3ty-1.2.0.apk');
      expect(model.fileSizeBytes, 26214400);
      expect(model.fileSizeLabel, isNull);
      expect(model.releaseDate, DateTime.utc(2026, 12, 6, 10, 0, 0));
      expect(model.releaseNotes, 'تحسين متابعة الأعلاف');
    });

    test('parses alternate column names and string size label', () {
      final model = AppReleaseModel.fromJson({
        'id': 42,
        'version': '2.0.1',
        'build_code': '21',
        'file_path': 'mazr3ty-2.0.1.apk',
        'file_size': '31.2 MB',
        'published_at': '2026-11-15',
        'notes': 'تحديث شامل للتقارير',
      });

      expect(model.id, '42');
      expect(model.versionName, '2.0.1');
      expect(model.buildNumber, 21);
      expect(model.apkPath, 'mazr3ty-2.0.1.apk');
      expect(model.fileSizeBytes, isNull);
      expect(model.fileSizeLabel, '31.2 MB');
      expect(model.releaseDate, DateTime(2026, 11, 15));
      expect(model.releaseNotes, 'تحديث شامل للتقارير');
    });

    test('converts to AppRelease entity with sanitized suggestedFileName', () {
      const model = AppReleaseModel(
        id: '1',
        versionName: '1.0.0+beta',
        buildNumber: 1,
        apkPath: 'mazr3ty.apk',
      );

      final entity = model.toEntity(downloadUrl: 'https://example.com/app.apk');

      expect(entity.downloadUrl, 'https://example.com/app.apk');
      expect(entity.suggestedFileName, 'mazr3ty-v1.0.0_beta.apk');
    });
  });
}
