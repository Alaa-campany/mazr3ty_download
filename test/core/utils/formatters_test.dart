import 'package:flutter_test/flutter_test.dart';
import 'package:mazr3ty_download/core/utils/file_size_formatter.dart';
import 'package:mazr3ty_download/core/utils/release_date_formatter.dart';

void main() {
  group('FileSizeFormatter', () {
    test('formats megabytes cleanly in Arabic', () {
      final result = FileSizeFormatter.format(bytes: 25 * 1024 * 1024);
      expect(result, '25.0 ميجابايت');
    });

    test('formats kilobytes cleanly in Arabic', () {
      final result = FileSizeFormatter.format(bytes: 512 * 1024);
      expect(result, '512.0 كيلوبايت');
    });

    test('falls back to rawLabel when bytes are absent', () {
      final result = FileSizeFormatter.format(rawLabel: '18.4 MB');
      expect(result, '18.4 MB');
    });

    test('returns fallback label when both bytes and rawLabel are missing', () {
      final result = FileSizeFormatter.format();
      expect(result, 'غير محدد');
    });
  });

  group('ReleaseDateFormatter', () {
    test('formats DateTime into Arabic day month year', () {
      final result = ReleaseDateFormatter.format(DateTime(2026, 12, 6));
      expect(result, '6 ديسمبر 2026');
    });

    test('returns fallback label when date is null', () {
      final result = ReleaseDateFormatter.format(null);
      expect(result, 'غير محدد');
    });
  });
}
