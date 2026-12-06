import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mazr3ty_download/core/config/app_config.dart';

void main() {
  tearDown(() {
    dotenv.clean();
  });

  group('AppConfig', () {
    test('reads Supabase URL and publishable key from flutter_dotenv', () {
      dotenv.loadFromString(
        envString: '''
SUPABASE_URL=https://wbjprkngzjcseisallfg.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_test_key
SUPABASE_APK_BUCKET=custom-bucket
SUPABASE_USE_SIGNED_URL=true
''',
      );

      final config = AppConfig.fromEnvironment();

      expect(config.supabaseUrl, 'https://wbjprkngzjcseisallfg.supabase.co');
      expect(config.supabasePublishableKey, 'sb_publishable_test_key');
      expect(config.apkBucket, 'custom-bucket');
      expect(config.useSignedUrl, isTrue);
      expect(config.hasUnsafeSecretKey, isFalse);
      expect(config.isConfigured, isTrue);
    });

    test('flags sb_secret_ keys as unsafe for Flutter Web client', () {
      const config = AppConfig(
        supabaseUrl: 'https://wbjprkngzjcseisallfg.supabase.co',
        supabasePublishableKey: 'sb_secret_do_not_use_in_browser',
      );

      expect(config.hasUnsafeSecretKey, isTrue);
      expect(config.isConfigured, isFalse);
    });
  });
}
