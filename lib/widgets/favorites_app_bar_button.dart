import 'package:flutter/material.dart';

import '../screens/favorites_screen.dart';
import '../services/favorites_service.dart';

/// Копче во AppBar што го отвора екранот со омилени (со бројач).
class FavoritesAppBarButton extends StatelessWidget {
  const FavoritesAppBarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FavoritesService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => IconButton(
        tooltip: 'Омилени рецепти',
        icon: Badge(
          isLabelVisible: service.count > 0,
          label: Text('${service.count}'),
          child: const Icon(Icons.favorite_outline),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FavoritesScreen()),
        ),
      ),
    );
  }
}
