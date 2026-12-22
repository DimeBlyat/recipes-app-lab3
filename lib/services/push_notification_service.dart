import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import 'navigation_service.dart';
import 'notification_service.dart';

/// Handler за пораки кога апликацијата е во позадина или затворена.
/// Мора да биде top-level функција означена со `vm:entry-point`.
/// Пораките со `notification` дел системот сам ги прикажува.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('FCM (позадина): ${message.messageId}');
}

/// Push нотификации преку Firebase Cloud Messaging.
class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  /// Topic на кој се праќа дневниот потсетник од Firebase конзолата.
  static const dailyTopic = 'daily_recipe';

  final _messaging = FirebaseMessaging.instance;

  String? _token;

  /// FCM токен на уредот – за „Send test message“ во Firebase конзолата.
  String? get token => _token;

  Future<void> init() async {
    if (!NotificationService.isSupported) return;

    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    // iOS: прикажи ги пораките и кога апликацијата е отворена.
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    try {
      _token = await _messaging.getToken();
      debugPrint('FCM token: $_token');
      await _messaging.subscribeToTopic(dailyTopic);
    } catch (e) {
      debugPrint('FCM token/topic грешка: $e');
    }
    _messaging.onTokenRefresh.listen((t) => _token = t);

    // Апликацијата е отворена → Android не ја прикажува пораката сам,
    // па ја прикажуваме со flutter_local_notifications.
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null || defaultTargetPlatform == TargetPlatform.iOS) return;
      NotificationService.instance.show(
        id: 100 + DateTime.now().millisecondsSinceEpoch % 100000,
        title: n.title ?? 'Рецепт на денот',
        body: n.body ?? 'Отвори ја апликацијата и види го рандом рецептот.',
      );
    });

    // Клик на push нотификација кога апликацијата е во позадина.
    FirebaseMessaging.onMessageOpenedApp
        .listen((_) => NavigationService.openRandomRecipe());

    // Клик на push нотификација кога апликацијата била затворена.
    final initial = await _messaging.getInitialMessage();
    if (initial != null) NavigationService.openRandomRecipe();
  }
}
