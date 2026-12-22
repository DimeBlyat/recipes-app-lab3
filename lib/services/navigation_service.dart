import 'package:flutter/material.dart';

import '../screens/meal_detail_screen.dart';

/// Глобална навигација – потребна за да се отвори екран од нотификација,
/// кога немаме `BuildContext`.
class NavigationService {
  NavigationService._();

  static final navigatorKey = GlobalKey<NavigatorState>();

  static bool _pendingRandomRecipe = false;

  /// Го отвора рандом рецептот на денот. Ако апликацијата сè уште не е
  /// изградена (стартувана е со клик на нотификација), го одложува отворањето.
  static void openRandomRecipe() {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      _pendingRandomRecipe = true;
      return;
    }
    navigator.push(
      MaterialPageRoute(builder: (_) => const MealDetailScreen.random()),
    );
  }

  /// Се повикува откако ќе се исцрта првиот frame.
  static void handlePendingNavigation() {
    if (_pendingRandomRecipe) {
      _pendingRandomRecipe = false;
      openRandomRecipe();
    }
  }
}
