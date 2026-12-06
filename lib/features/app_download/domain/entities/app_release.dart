/// Domain entity representing a publishable Android APK release of Mazr3ty.
final class AppRelease {
  const AppRelease({
    required this.id,
    required this.versionName,
    required this.buildNumber,
    required this.apkPath,
    required this.downloadUrl,
    this.fileSizeBytes,
    this.fileSizeLabel,
    this.releaseDate,
    this.releaseNotes,
  });

  final String id;
  final String versionName;
  final int buildNumber;
  final String apkPath;
  final String downloadUrl;
  final int? fileSizeBytes;
  final String? fileSizeLabel;
  final DateTime? releaseDate;
  final String? releaseNotes;

  /// Clean filename suggested to the browser when downloading the APK.
  String get suggestedFileName {
    final sanitizedVersion =
        versionName.trim().replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    if (sanitizedVersion.isEmpty) {
      return 'mazr3ty.apk';
    }
    return 'mazr3ty-v$sanitizedVersion.apk';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppRelease &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          versionName == other.versionName &&
          buildNumber == other.buildNumber &&
          apkPath == other.apkPath &&
          downloadUrl == other.downloadUrl &&
          fileSizeBytes == other.fileSizeBytes &&
          fileSizeLabel == other.fileSizeLabel &&
          releaseDate == other.releaseDate &&
          releaseNotes == other.releaseNotes;

  @override
  int get hashCode => Object.hash(
        id,
        versionName,
        buildNumber,
        apkPath,
        downloadUrl,
        fileSizeBytes,
        fileSizeLabel,
        releaseDate,
        releaseNotes,
      );
}
