/// Formats raw byte sizes or size strings into clean Arabic labels.
abstract final class FileSizeFormatter {
  static String format({int? bytes, String? rawLabel}) {
    if (bytes != null && bytes > 0) {
      return formatBytes(bytes);
    }
    final trimmed = rawLabel?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      final parsed = int.tryParse(trimmed);
      if (parsed != null && parsed > 0) {
        return formatBytes(parsed);
      }
      return trimmed;
    }
    return 'غير محدد';
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) {
      return 'غير محدد';
    }
    const kb = 1024;
    const mb = kb * 1024;
    const gb = mb * 1024;

    if (bytes < kb) {
      return '$bytes بايت';
    }
    if (bytes < mb) {
      return '${(bytes / kb).toStringAsFixed(1)} كيلوبايت';
    }
    if (bytes < gb) {
      return '${(bytes / mb).toStringAsFixed(1)} ميجابايت';
    }
    return '${(bytes / gb).toStringAsFixed(2)} جيجابايت';
  }
}
