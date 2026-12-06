import '../../domain/entities/app_release.dart';

/// Data model mapping a row from Supabase `app_releases` to [AppRelease].
final class AppReleaseModel {
  const AppReleaseModel({
    required this.id,
    required this.versionName,
    required this.buildNumber,
    required this.apkPath,
    this.fileSizeBytes,
    this.fileSizeLabel,
    this.releaseDate,
    this.releaseNotes,
    this.storageBucket,
  });

  factory AppReleaseModel.fromJson(Map<String, dynamic> json) {
    final versionRaw = json['version_name'] ??
        json['version'] ??
        json['version_number'] ??
        '';
    final buildRaw = json['build_number'] ??
        json['build_code'] ??
        json['version_code'];
    final apkPathRaw = json['apk_path'] ?? json['file_path'] ?? '';
    final sizeRaw = json['file_size_bytes'] ?? json['file_size'];
    final releaseDateRaw =
        json['release_date'] ?? json['published_at'] ?? json['created_at'];
    final notesRaw =
        json['release_notes'] ?? json['notes'] ?? json['changelog'];
    final bucketRaw = json['storage_bucket'] ?? json['bucket'];

    final (sizeBytes, sizeLabel) = _parseFileSize(sizeRaw);

    return AppReleaseModel(
      id: (json['id'] ?? '').toString(),
      versionName: versionRaw.toString().trim(),
      buildNumber: _parseBuildNumber(buildRaw),
      apkPath: apkPathRaw.toString().trim(),
      fileSizeBytes: sizeBytes,
      fileSizeLabel: sizeLabel,
      releaseDate: releaseDateRaw == null
          ? null
          : DateTime.tryParse(releaseDateRaw.toString().trim()),
      releaseNotes: _parseOptionalText(notesRaw),
      storageBucket: _parseOptionalText(bucketRaw),
    );
  }

  final String id;
  final String versionName;
  final int buildNumber;
  final String apkPath;
  final int? fileSizeBytes;
  final String? fileSizeLabel;
  final DateTime? releaseDate;
  final String? releaseNotes;
  final String? storageBucket;

  String get suggestedFileName {
    final sanitizedVersion =
        versionName.trim().replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    if (sanitizedVersion.isEmpty) {
      return 'mazr3ty.apk';
    }
    return 'mazr3ty-v$sanitizedVersion.apk';
  }

  AppRelease toEntity({required String downloadUrl}) {
    return AppRelease(
      id: id,
      versionName: versionName,
      buildNumber: buildNumber,
      apkPath: apkPath,
      downloadUrl: downloadUrl,
      fileSizeBytes: fileSizeBytes,
      fileSizeLabel: fileSizeLabel,
      releaseDate: releaseDate,
      releaseNotes: releaseNotes,
    );
  }

  static int _parseBuildNumber(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.trim()) ?? 0;
    }
    return 0;
  }

  static (int?, String?) _parseFileSize(Object? value) {
    if (value == null) {
      return (null, null);
    }
    if (value is int) {
      return (value, null);
    }
    if (value is num) {
      return (value.toInt(), null);
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        return (null, null);
      }
      final parsedInt = int.tryParse(trimmed);
      if (parsedInt != null) {
        return (parsedInt, null);
      }
      return (null, trimmed);
    }
    return (null, null);
  }

  static String? _parseOptionalText(Object? value) {
    if (value == null) {
      return null;
    }
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
