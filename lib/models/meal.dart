import 'ingredient.dart';
import 'meal_summary.dart';

/// Целосен рецепт (од `lookup.php`, `search.php` и `random.php`).
class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String? youtubeUrl;
  final List<String> tags;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.youtubeUrl,
    required this.tags,
    required this.ingredients,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    // API-то враќа strIngredient1..20 и strMeasure1..20 како посебни полиња.
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] as String? ?? '').trim();
      final measure = (json['strMeasure$i'] as String? ?? '').trim();
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    final youtube = (json['strYoutube'] as String? ?? '').trim();
    final tags = (json['strTags'] as String? ?? '')
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    return Meal(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      category: json['strCategory'] as String? ?? '',
      area: json['strArea'] as String? ?? '',
      instructions: (json['strInstructions'] as String? ?? '').trim(),
      thumbnail: json['strMealThumb'] as String? ?? '',
      youtubeUrl: youtube.isEmpty ? null : youtube,
      tags: tags,
      ingredients: ingredients,
    );
  }

  /// Инструкциите поделени на чекори (без празни редови и „STEP 1“ наслови).
  List<String> get steps {
    final stepHeader = RegExp(r'^(step\s*)?\d+[.)]?$', caseSensitive: false);
    return instructions
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !stepHeader.hasMatch(line))
        .toList();
  }

  MealSummary toSummary() =>
      MealSummary(id: id, name: name, thumbnail: thumbnail);
}
