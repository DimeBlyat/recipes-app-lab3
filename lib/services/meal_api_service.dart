import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';
import '../models/meal_category.dart';
import '../models/meal_summary.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Сите повици кон TheMealDB се на едно место.
class MealApiService {
  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const _timeout = Duration(seconds: 15);

  static final MealApiService instance = MealApiService();

  final http.Client _client;

  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String>? query,
  ]) async {
    final uri = Uri.parse('$_baseUrl/$endpoint').replace(queryParameters: query);
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException('Серверот врати грешка (${response.statusCode}).');
      }
      return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Не може да се поврзе со серверот. Проверете ја интернет конекцијата.',
      );
    }
  }

  /// `categories.php`
  Future<List<MealCategory>> fetchCategories() async {
    final data = await _get('categories.php');
    final list = data['categories'] as List<dynamic>? ?? [];
    return list
        .map((e) => MealCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `filter.php?c={category}`
  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final data = await _get('filter.php', {'c': category});
    final list = data['meals'] as List<dynamic>? ?? [];
    return list
        .map((e) => MealSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `search.php?s={query}` – враќа null наместо листа кога нема резултати.
  Future<List<Meal>> searchMeals(String query) async {
    final data = await _get('search.php', {'s': query});
    final list = data['meals'] as List<dynamic>? ?? [];
    return list.map((e) => Meal.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `lookup.php?i={id}`
  Future<Meal> fetchMealById(String id) async {
    final data = await _get('lookup.php', {'i': id});
    final list = data['meals'] as List<dynamic>?;
    if (list == null || list.isEmpty) {
      throw const ApiException('Рецептот не е пронајден.');
    }
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }

  /// `random.php`
  Future<Meal> fetchRandomMeal() async {
    final data = await _get('random.php');
    final list = data['meals'] as List<dynamic>?;
    if (list == null || list.isEmpty) {
      throw const ApiException('Не беше вратен рандом рецепт.');
    }
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }
}
