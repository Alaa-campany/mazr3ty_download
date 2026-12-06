import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../models/app_release_model.dart';

/// Remote data source responsible for fetching release rows and APK URLs.
abstract interface class ReleaseRemoteDataSource {
  Future<AppReleaseModel?> fetchLatestRelease();

  Future<String> resolveApkDownloadUrl(AppReleaseModel release);
}

/// Supabase implementation querying `app_releases` and Supabase Storage.
final class SupabaseReleaseRemoteDataSource implements ReleaseRemoteDataSource {
  const SupabaseReleaseRemoteDataSource({
    required SupabaseClient client,
    required AppConfig config,
  })  : _client = client,
        _config = config;

  final SupabaseClient _client;
  final AppConfig _config;

  static const String _releasesTable = 'app_releases';

  @override
  Future<AppReleaseModel?> fetchLatestRelease() async {
    final response = await _client
        .from(_releasesTable)
        .select()
        .order('release_date', ascending: false)
        .order('build_number', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return AppReleaseModel.fromJson(response);
  }

  @override
  Future<String> resolveApkDownloadUrl(AppReleaseModel release) async {
    final rawPath = release.apkPath.trim();
    if (rawPath.isEmpty) {
      throw const StorageException('Missing apk_path for release');
    }

    if (rawPath.startsWith('https://') || rawPath.startsWith('http://')) {
      return rawPath;
    }

    final bucket = (release.storageBucket?.trim().isNotEmpty ?? false)
        ? release.storageBucket!.trim()
        : _config.apkBucket;

    var normalizedPath = rawPath.replaceFirst(RegExp(r'^/+'), '');
    final bucketPrefix = '$bucket/';
    if (normalizedPath.startsWith(bucketPrefix)) {
      normalizedPath = normalizedPath.substring(bucketPrefix.length);
    }

    if (normalizedPath.isEmpty) {
      throw const StorageException('Invalid apk_path inside storage bucket');
    }

    final storageBucket = _client.storage.from(bucket);
    final downloadBehavior = DownloadBehavior.named(release.suggestedFileName);

    if (_config.useSignedUrl) {
      return storageBucket.createSignedUrl(
        normalizedPath,
        3600,
        download: downloadBehavior,
      );
    }

    return storageBucket.getPublicUrl(
      normalizedPath,
      download: downloadBehavior,
    );
  }
}
