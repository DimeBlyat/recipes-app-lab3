import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder_settings.dart';
import 'navigation_service.dart';

/// Локални нотификации:
///  * дневен закажан потсетник „Рандом рецепт на денот“ (во време по избор),
///  * прикажување на Firebase пораки кога апликацијата е отворена.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  /// Payload што значи „отвори рандом рецепт“.
  static const randomRecipePayload = 'random_recipe';

  static const _dailyReminderId = 1;
  static const _testNotificationId = 2;

  static const _prefEnabled = 'reminder_enabled';
  static const _prefHour = 'reminder_hour';
  static const _prefMinute = 'reminder_minute';

  /// Каналот се користи и за FCM пораки (види AndroidManifest.xml).
  static const channel = AndroidNotificationChannel(
    'daily_recipe',
    'Рецепт на денот',
    description: 'Дневен потсетник за рандом рецептот на денот',
    importance: Importance.high,
  );

  final _plugin = FlutterLocalNotificationsPlugin();

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  NotificationDetails get _details => NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      );

  Future<void> init() async {
    if (!isSupported) return;

    await _configureLocalTimeZone();

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          // Дозволата ја бара Firebase Messaging во PushNotificationService.
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(channel);
    // Дозволата за нотификации (Android 13+ / iOS) ја бара PushNotificationService.

    // Ако апликацијата е стартувана со клик на нашата нотификација.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      NavigationService.openRandomRecipe();
    }

    // При секое стартување повторно го закажуваме потсетникот.
    await _applySettings(await loadSettings());
  }

  Future<void> _configureLocalTimeZone() async {
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Skopje'));
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    NavigationService.openRandomRecipe();
  }

  // ---------------------------------------------------------------------------
  // Поставки за потсетникот

  Future<ReminderSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final d = ReminderSettings.defaults;
    return ReminderSettings(
      enabled: prefs.getBool(_prefEnabled) ?? d.enabled,
      time: TimeOfDay(
        hour: prefs.getInt(_prefHour) ?? d.time.hour,
        minute: prefs.getInt(_prefMinute) ?? d.time.minute,
      ),
    );
  }

  Future<void> saveSettings(ReminderSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabled, settings.enabled);
    await prefs.setInt(_prefHour, settings.time.hour);
    await prefs.setInt(_prefMinute, settings.time.minute);
    await _applySettings(settings);
  }

  Future<void> _applySettings(ReminderSettings settings) async {
    if (!isSupported) return;
    await _plugin.cancel(id: _dailyReminderId);
    if (settings.enabled) {
      await _scheduleDailyReminder(settings.time);
    }
  }

  // ---------------------------------------------------------------------------
  // Нотификации

  Future<void> _scheduleDailyReminder(TimeOfDay time) async {
    await _plugin.zonedSchedule(
      id: _dailyReminderId,
      title: '🍳 Рецепт на денот те чека!',
      body: 'Отвори ја апликацијата и види кој рандом рецепт ќе го готвиш денес.',
      scheduledDate: _nextInstanceOf(time),
      notificationDetails: _details,
      // Не бара посебна дозвола за „exact alarms“; може да доцни неколку минути.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // Се повторува секој ден во истото време.
      matchDateTimeComponents: DateTimeComponents.time,
      payload: randomRecipePayload,
    );
  }

  tz.TZDateTime _nextInstanceOf(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// Веднаш прикажува нотификација (за тестирање и за FCM во foreground).
  Future<void> show({
    required String title,
    required String body,
    int id = _testNotificationId,
  }) async {
    if (!isSupported) return;
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
      payload: randomRecipePayload,
    );
  }

  Future<void> showTestNotification() => show(
        title: '🍳 Рецепт на денот те чека!',
        body: 'Ова е тест нотификација. Кликни за да видиш рандом рецепт.',
      );
}
