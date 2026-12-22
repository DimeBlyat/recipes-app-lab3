# Рецепти – Лабораториска вежба 3

Надградба на апликацијата од вежба 2 (TheMealDB) со **омилени рецепти**, поврзување со **Firebase** и **нотификации** за рандом рецептот на денот.

## Што е ново во вежба 3

| Барање | Решение |
|---|---|
| **Омилени рецепти** | Секоја картичка на рецепт има копче ♡ (и на деталниот приказ). Омилените се чуваат локално (`shared_preferences`) и остануваат по рестарт. Нов екран **Омилени рецепти** се отвора од ♡ во AppBar, со бројач на омилени. |
| **Firebase** | Проектот е регистриран во Firebase конзолата и поврзан со `flutterfire configure` (`firebase_core`, `lib/firebase_options.dart`). |
| **Нотификации** | **Локална:** дневен потсетник „🍳 Рецепт на денот те чека!“ во време по избор (стандардно 10:00), закажан со `flutter_local_notifications` + `timezone`. **Push (FCM):** `firebase_messaging`, уредот е претплатен на topic `daily_recipe`, а од Firebase конзолата се праќа дневна кампања. Клик на која било нотификација го отвора **рандом рецептот на денот**. |

Екранот **Нотификации** (🔔 на почетниот екран) овозможува вклучување/исклучување на потсетникот, избор на време, тест нотификација и приказ на FCM токенот.

## Структура на проектот

```
lib/
├── main.dart                          # Firebase init, нотификации, MaterialApp
├── firebase_options.dart              # генерирано од `flutterfire configure`
├── models/
│   ├── meal_category.dart
│   ├── meal_summary.dart              # + toJson за омилени
│   ├── meal.dart
│   ├── ingredient.dart
│   └── reminder_settings.dart         # НОВО – вклучен/време на потсетник
├── services/
│   ├── meal_api_service.dart
│   ├── favorites_service.dart         # НОВО – омилени (ChangeNotifier + shared_preferences)
│   ├── notification_service.dart      # НОВО – локални/закажани нотификации
│   ├── push_notification_service.dart # НОВО – Firebase Cloud Messaging
│   └── navigation_service.dart        # НОВО – отворање екран од нотификација
├── screens/
│   ├── categories_screen.dart
│   ├── meals_screen.dart
│   ├── meal_detail_screen.dart
│   ├── favorites_screen.dart          # НОВО
│   └── reminder_settings_screen.dart  # НОВО
└── widgets/
    ├── favorite_button.dart           # НОВО – срце ♡/❤
    ├── favorites_app_bar_button.dart  # НОВО – ♡ со бројач во AppBar
    ├── meal_grid.dart                 # НОВО – заеднички grid
    ├── meal_grid_tile.dart            # + копче за омилени
    └── … (од вежба 2)
```

## Поставување

Потребно: Flutter 3.38.1+ и Android емулатор/уред со **Google Play** (Android 7.0+).

```bash
flutter pub get

# Firebase (еднократно)
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure      # избери го Firebase проектот и платформа Android

flutter run
```

Во `android/app/build.gradle.kts` се додадени desugaring (го бара `flutter_local_notifications`) и `minSdk = 24` (го бара `firebase_messaging`).

### Праќање push нотификација од Firebase

1. **Firebase конзола → Messaging → New campaign → Notifications**
2. Наслов: `🍳 Рецепт на денот`, текст: `Отвори ја апликацијата и види го рандом рецептот на денот!`
3. Target → **Topic** → `daily_recipe` (или *Send test message* со FCM токенот од екранот Нотификации)
4. Scheduling → **Recurring** → Daily, во избрано време → Publish

## Screenshots

| Почетен екран | Срце на картичките | Омилени рецепти |
|:---:|:---:|:---:|
| <img src="screenshots/lab3_01_home.png" width="230"> | <img src="screenshots/lab3_02_favorite_cards.png" width="230"> | <img src="screenshots/lab3_03_favorites.png" width="230"> |

| Поставки за нотификации | Локална нотификација | Push нотификација (FCM) |
|:---:|:---:|:---:|
| <img src="screenshots/lab3_04_settings.png" width="230"> | <img src="screenshots/lab3_05_local_notification.png" width="230"> | <img src="screenshots/lab3_06_push_notification.png" width="230"> |

| Рандом рецепт отворен од нотификација | Firebase конзола |
|:---:|:---:|
| <img src="screenshots/lab3_07_random_from_notification.png" width="230"> | <img src="screenshots/lab3_08_firebase_console.png" width="360"> |

---

### Од вежба 2

Категории (`categories.php`), јадења по категорија во grid (`filter.php`), пребарување (`search.php`), детален рецепт (`lookup.php`) и рандом рецепт (`random.php`).

| Категории | Јадења по категорија | Детален рецепт |
|:---:|:---:|:---:|
| <img src="screenshots/01_categories.png" width="230"> | <img src="screenshots/03_meals_grid.png" width="230"> | <img src="screenshots/05_meal_detail.png" width="230"> |
