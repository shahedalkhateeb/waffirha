import 'package:flutter/material.dart';

/// Picks a new time on the same day as [current].
Future<DateTime?> pickTime(BuildContext context, DateTime current) async {
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(current),
    helpText: 'اختاري الوقت',
    confirmText: 'تأكيد',
    cancelText: 'إلغاء',
  );
  if (time == null) return null;
  return DateTime(current.year, current.month, current.day, time.hour, time.minute);
}
