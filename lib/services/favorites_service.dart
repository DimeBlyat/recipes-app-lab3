import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal_summary.dart';

/// Ги чува омилените рецепти локално (shared_preferences) и ги известува
/// екраните кога листата ќе се промени.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  static const _storageKey = 'favorite_meals';

  // LinkedHashMap – го чува редоследот на додавање.
  final Map<String, MealSummary> _favorites = {};

  /// Омилените рецепти, најново додадените први.
  List<MealSummary> get favorites => _favorites.values.toList().reversed.toList();

  int get count => _favorites.length;

  bool isFavorite(String mealId) => _favorites.containsKey(mealId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    _favorites.clear();
    for (final item in raw) {
      try {
        final meal = MealSummary.fromJson(jsonDecode(item) as Map<String, dynamic>);
        if (meal.id.isNotEmpty) _favorites[meal.id] = meal;
      } catch (_) {
        // Прескокни оштетени записи.
      }
    }
    notifyListeners();
  }

  /// Додава или отстранува рецепт. Враќа `true` ако рецептот сега е омилен.
  Future<bool> toggle(MealSummary meal) async {
    final nowFavorite = !isFavorite(meal.id);
    if (nowFavorite) {
      _favorites[meal.id] = meal;
    } else {
      _favorites.remove(meal.id);
    }
    notifyListeners();
    await _save();
    return nowFavorite;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _favorites.values.map((m) => jsonEncode(m.toJson())).toList(),
    );
  }
}
