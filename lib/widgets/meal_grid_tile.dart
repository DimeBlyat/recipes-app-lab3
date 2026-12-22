import 'package:flutter/material.dart';

import '../models/meal_summary.dart';
import 'app_network_image.dart';
import 'favorite_button.dart';

/// Картичка за рецепт во grid-от: слика, име и срце за омилени.
class MealGridTile extends StatelessWidget {
  final MealSummary meal;
  final VoidCallback onTap;

  const MealGridTile({super.key, required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(meal.thumbnail),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: FavoriteButton(meal: meal, onImage: true),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Text(
                meal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
