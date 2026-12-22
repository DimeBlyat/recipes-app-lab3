import 'package:flutter/material.dart';

import '../models/meal_summary.dart';
import '../screens/meal_detail_screen.dart';
import 'meal_grid_tile.dart';

/// Grid со рецепти – се користи на екранот за категорија и за омилени.
class MealGrid extends StatelessWidget {
  final List<MealSummary> meals;

  const MealGrid({super.key, required this.meals});

  void _openMeal(BuildContext context, MealSummary meal) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(mealId: meal.id, title: meal.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: meals.length,
      itemBuilder: (context, index) {
        final meal = meals[index];
        return MealGridTile(
          key: ValueKey(meal.id),
          meal: meal,
          onTap: () => _openMeal(context, meal),
        );
      },
    );
  }
}
