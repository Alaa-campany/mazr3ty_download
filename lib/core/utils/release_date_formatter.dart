/// Deterministic Arabic Gregorian date formatter for release dates.
abstract final class ReleaseDateFormatter {
  static const List<String> _arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String format(DateTime? date) {
    if (date == null) {
      return 'غير محدد';
    }
    final local = date.toLocal();
    final monthName = _arabicMonths[local.month - 1];
    return '${local.day} $monthName ${local.year}';
  }
}
