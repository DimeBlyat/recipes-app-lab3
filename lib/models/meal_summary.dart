/// Скратен приказ на јадење (од `filter.php` – само id, име и слика).
/// Се користи и за зачувување на омилените рецепти.
class MealSummary {
  final String id;
  final String name;
  final String thumbnail;

  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnail,
  });

  factory MealSummary.fromJson(Map<String, dynamic> json) {
    return MealSummary(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      thumbnail: json['strMealThumb'] as String? ?? '',
    );
  }

  /// Ист формат како API-то, за да може да се прочита со [MealSummary.fromJson].
  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strMealThumb': thumbnail,
      };
}
