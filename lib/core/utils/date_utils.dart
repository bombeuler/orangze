extension DateUtils on DateTime {
  String toDisplayDate(String locale) {
    final months = locale.startsWith('zh')
        ? const [
            '',
            '1月',
            '2月',
            '3月',
            '4月',
            '5月',
            '6月',
            '7月',
            '8月',
            '9月',
            '10月',
            '11月',
            '12月',
          ]
        : const [
            '',
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ];
    return '$year-${months[month]}-${day.toString().padLeft(2, '0')}';
  }

  bool get isExpired => isBefore(DateTime.now());

  bool get isExpiringSoon =>
      isAfter(DateTime.now()) &&
      difference(DateTime.now()).inDays <= 7 &&
      !isExpired;
}
