import 'package:flutter_test/flutter_test.dart';

import 'package:recipes_app/models/meal.dart';

void main() {
  test('Meal.fromJson ги собира состојките, таговите и чекорите', () {
    final meal = Meal.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strInstructions': 'STEP 1\r\nPreheat oven.\r\n\r\nSTEP 2\r\nBake.',
      'strMealThumb': 'https://example.com/a.jpg',
      'strTags': 'Meat,Casserole',
      'strYoutube': '',
      'strIngredient1': 'soy sauce',
      'strMeasure1': '3/4 cup',
      'strIngredient2': '',
      'strMeasure2': ' ',
      'strIngredient3': null,
      'strMeasure3': null,
    });

    expect(meal.ingredients.length, 1);
    expect(meal.ingredients.first.measure, '3/4 cup');
    expect(meal.tags, ['Meat', 'Casserole']);
    expect(meal.youtubeUrl, isNull);
    expect(meal.steps, ['Preheat oven.', 'Bake.']);
  });
}
