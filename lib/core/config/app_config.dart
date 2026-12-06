import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration for Supabase integration.
///
/// Values are resolved from `--dart-define` first, then from `.env` via
/// `flutter_dotenv`:
/// - `SUPABASE_URL`
/// - `SUPABASE_PUBLISHABLE_KEY` (or legacy `SUPABASE_ANON_KEY`)
/// - `SUPABASE_APK_BUCKET` (optional, defaults to `app-releases`)
/// - `SUPABASE_USE_SIGNED_URL` (optional, defaults to `false`)
final class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    this.apkBucket = defaultApkBucket,
    this.useSignedUrl = false,
  });

  factory AppConfig.fromEnvironment() {
    const defineUrl = String.fromEnvironment('SUPABASE_URL');
    const definePublishableKey =
        String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    const defineAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    const defineBucket = String.fromEnvironment('SUPABASE_APK_BUCKET');
    const defineUseSigned =
        String.fromEnvironment('SUPABASE_USE_SIGNED_URL');

    final url = _resolveValue(defineUrl, 'SUPABASE_URL');
    final publishableKey =
        _resolveValue(definePublishableKey, 'SUPABASE_PUBLISHABLE_KEY');
    final anonKey = _resolveValue(defineAnonKey, 'SUPABASE_ANON_KEY');
    final bucket = _resolveValue(defineBucket, 'SUPABASE_APK_BUCKET');
    final useSignedRaw =
        _resolveValue(defineUseSigned, 'SUPABASE_USE_SIGNED_URL');

    return AppConfig(
      supabaseUrl: url,
      supabasePublishableKey:
          publishableKey.isNotEmpty ? publishableKey : anonKey,
      apkBucket: bucket.isNotEmpty ? bucket : defaultApkBucket,
      useSignedUrl: useSignedRaw.toLowerCase() == 'true',
    );
  }

  static const String defaultApkBucket = 'app-releases';

  final String supabaseUrl;
  final String supabasePublishableKey;
  final String apkBucket;
  final bool useSignedUrl;

  /// Guards against accidentally embedding a privileged Supabase secret key
  /// (`sb_secret_...`) in a public Flutter Web bundle.
  bool get hasUnsafeSecretKey =>
      supabasePublishableKey.startsWith('sb_secret_');

  bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      supabasePublishableKey.isNotEmpty &&
      !hasUnsafeSecretKey;

  static String _resolveValue(String dartDefineValue, String envKey) {
    final trimmedDefine = dartDefineValue.trim();
    if (trimmedDefine.isNotEmpty) {
      return trimmedDefine;
    }
    if (!dotenv.isInitialized) {
      return '';
    }
    return (dotenv.maybeGet(envKey) ?? '').trim();
  }
}
