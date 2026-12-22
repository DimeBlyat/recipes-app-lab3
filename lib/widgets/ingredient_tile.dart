import 'package:flutter/material.dart';

import '../models/ingredient.dart';
import 'app_network_image.dart';

/// Ред во листата на состојки: сликичка, име и количина.
class IngredientTile extends StatelessWidget {
  final Ingredient ingredient;

  const IngredientTile({super.key, required this.ingredient});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: AppNetworkImage(ingredient.thumbnail, fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(ingredient.name, style: textTheme.bodyLarge)),
          if (ingredient.measure.isNotEmpty)
            Text(
              ingredient.measure,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
