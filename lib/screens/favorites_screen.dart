import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../widgets/meal_grid.dart';

/// Екран со омилените рецепти.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FavoritesService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Омилени рецепти')),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final favorites = service.favorites;
          if (favorites.isEmpty) return const _EmptyFavorites();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  '${favorites.length} '
                  '${favorites.length == 1 ? 'омилен рецепт' : 'омилени рецепти'}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              Expanded(child: MealGrid(meals: favorites)),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text('Немате омилени рецепти', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text(
              'Притиснете го срцето ♡ на картичката на некој рецепт '
              'за да го додадете тука.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
