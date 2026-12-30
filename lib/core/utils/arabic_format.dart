/// Formatting helpers for Arabic numerals, prices, dates and times.
abstract final class ArabicFormat {
  static const _digits = '٠١٢٣٤٥٦٧٨٩';
  static const _weekdays = [
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد', //
  ];
  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', //
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  static String number(Object value) =>
      value.toString().replaceAllMapped(RegExp('[0-9]'), (m) => _digits[int.parse(m[0]!)]);

  /// Accepts both Arabic and Latin digits typed by the user.
  static int? parseNumber(String text) {
    final latin = text.trim().split('').map((c) {
      final i = _digits.indexOf(c);
      return i < 0 ? c : '$i';
    }).join();
    return int.tryParse(latin);
  }

  static String money(int value) => '${number(value)} شيكل';

  static String pages(int count) => switch (count) {
    1 => 'صفحة واحدة',
    2 => 'صفحتان',
    >= 3 && <= 10 => '${number(count)} صفحات',
    _ => '${number(count)} صفحة',
  };

  static String weekday(DateTime d) => _weekdays[d.weekday - 1];
  static String month(DateTime d) => _months[d.month - 1];
  static String dayMonth(DateTime d) => '${number(d.day)} ${month(d)}';
  static String date(DateTime d) => '${dayMonth(d)} ${number(d.year)}';
  static String fullDate(DateTime d) => '${weekday(d)} ${date(d)}';

  static String clock(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return number(d.minute == 0 ? '$hour' : '$hour:${d.minute.toString().padLeft(2, '0')}');
  }

  /// ٤ مساءً / ١٠:٥٤ ص
  static String time(DateTime d) => '${clock(d)} ${d.hour < 12 ? 'ص' : 'مساءً'}';

  /// ٤ مساءً / ١٠:٥٤ صباحًا
  static String timeLong(DateTime d) => '${clock(d)} ${d.hour < 12 ? 'صباحًا' : 'مساءً'}';

  /// ٥ إلى ٩ مساءً
  static String range(DateTime start, DateTime end) {
    final samePeriod = (start.hour < 12) == (end.hour < 12);
    return '${samePeriod ? clock(start) : time(start)} إلى ${time(end)}';
  }

  /// 10:24, used in chat bubbles.
  static String stamp(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  /// Removes diacritics and unifies letters so that search is forgiving.
  static String normalize(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[\u064B-\u0652]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim();
}
