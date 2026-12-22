import 'package:flutter/material.dart';

/// Поставки за дневниот потсетник „Рандом рецепт на денот“.
class ReminderSettings {
  final bool enabled;
  final TimeOfDay time;

  const ReminderSettings({required this.enabled, required this.time});

  /// Стандардно: вклучен, секој ден во 10:00.
  static const defaults =
      ReminderSettings(enabled: true, time: TimeOfDay(hour: 10, minute: 0));

  ReminderSettings copyWith({bool? enabled, TimeOfDay? time}) =>
      ReminderSettings(enabled: enabled ?? this.enabled, time: time ?? this.time);

  /// Време во формат „HH:mm“.
  String get formattedTime =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}
