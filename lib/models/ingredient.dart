/// Една состојка со количина (strIngredientN + strMeasureN).
class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});

  /// Сликичка за состојката од TheMealDB.
  String get thumbnail =>
      'https://www.themealdb.com/images/ingredients/${Uri.encodeComponent(name)}-Small.png';
}
