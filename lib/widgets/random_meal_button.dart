import 'package:flutter/material.dart';

import '../screens/meal_detail_screen.dart';

/// Копче во AppBar што отвора рандом рецепт на денот.
class RandomMealButton extends StatelessWidget {
  const RandomMealButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.casino_outlined),
      tooltip: 'Рандом рецепт на денот',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const MealDetailScreen.random()),
      ),
    );
  }
}
