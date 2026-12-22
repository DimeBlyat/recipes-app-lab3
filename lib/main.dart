import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart'; // се генерира со `flutterfire configure`
import 'screens/categories_screen.dart';
import 'services/favorites_service.dart';
import 'services/navigation_service.dart';
import 'services/notification_service.dart';
import 'services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // 2. Омилени рецепти од локалната меморија
  await FavoritesService.instance.load();

  runApp(const RecipesApp());

  // 3. Нотификации – по runApp, за дијалогот за дозвола да не го блокира стартот.
  await _initNotifications();
}

Future<void> _initNotifications() async {
  // Грешка тука (на пр. емулатор без Google Play) не смее да ја сруши апликацијата.
  try {
    await NotificationService.instance.init(); // локални – дневен потсетник
  } catch (e) {
    debugPrint('Локални нотификации не се иницијализираа: $e');
  }
  try {
    await PushNotificationService.instance.init(); // push – FCM
  } catch (e) {
    debugPrint('FCM не се иницијализираше: $e');
  }
  // Ако апликацијата е отворена со клик на нотификација → рандом рецепт.
  NavigationService.handlePendingNavigation();
}

class RecipesApp extends StatelessWidget {
  const RecipesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти',
      debugShowCheckedModeBanner: false,
      navigatorKey: NavigationService.navigatorKey,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepOrange,
      ),
      home: const CategoriesScreen(),
    );
  }
}
