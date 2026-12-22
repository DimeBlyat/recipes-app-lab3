import 'package:flutter/material.dart';

import '../models/meal_summary.dart';
import '../services/favorites_service.dart';

/// Срце за додавање/отстранување на рецепт од омилени.
///
/// [onImage] = true → бело копче со сенка, за поставување врз слика.
class FavoriteButton extends StatelessWidget {
  final MealSummary meal;
  final bool onImage;

  const FavoriteButton({super.key, required this.meal, this.onImage = false});

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final added = await FavoritesService.instance.toggle(meal);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(added
              ? '„${meal.name}“ е додаден во омилени ❤️'
              : '„${meal.name}“ е отстранет од омилени'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final service = FavoritesService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final isFavorite = service.isFavorite(meal.id);
        final icon = Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.redAccent : (onImage ? Colors.black54 : null),
        );
        final tooltip = isFavorite ? 'Отстрани од омилени' : 'Додај во омилени';

        if (!onImage) {
          return IconButton(
            icon: icon,
            tooltip: tooltip,
            onPressed: () => _toggle(context),
          );
        }
        return Material(
          color: Colors.white.withValues(alpha: 0.9),
          shape: const CircleBorder(),
          elevation: 2,
          child: IconButton(
            icon: icon,
            iconSize: 22,
            tooltip: tooltip,
            visualDensity: VisualDensity.compact,
            onPressed: () => _toggle(context),
          ),
        );
      },
    );
  }
}
