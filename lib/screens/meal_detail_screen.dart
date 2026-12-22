import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/app_network_image.dart';
import '../widgets/favorite_button.dart';
import '../widgets/ingredient_tile.dart';
import '../widgets/status_views.dart';

/// Детален приказ на рецепт.
///
/// `MealDetailScreen(mealId: ...)` → lookup.php?i={id}
/// `MealDetailScreen.random()`     → random.php (рецепт на денот)
class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final String? title;

  const MealDetailScreen({super.key, required String this.mealId, this.title});

  const MealDetailScreen.random({super.key})
      : mealId = null,
        title = null;

  bool get isRandom => mealId == null;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final _api = MealApiService.instance;
  late Future<Meal> _mealFuture;

  @override
  void initState() {
    super.initState();
    _mealFuture = _load();
  }

  Future<Meal> _load() => widget.isRandom
      ? _api.fetchRandomMeal()
      : _api.fetchMealById(widget.mealId!);

  void _reload() => setState(() => _mealFuture = _load());

  String get _fallbackTitle =>
      widget.isRandom ? 'Рецепт на денот' : (widget.title ?? 'Рецепт');

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Meal>(
      future: _mealFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text(_fallbackTitle)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(_fallbackTitle)),
            body: ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            ),
          );
        }
        return Scaffold(body: _buildRecipe(context, snapshot.data!));
      },
    );
  }

  Widget _buildRecipe(BuildContext context, Meal meal) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final steps = meal.steps;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 300,
          actions: [
            FavoriteButton(meal: meal.toSummary(), onImage: true),
            const SizedBox(width: 4),
            if (widget.isRandom)
              IconButton(
                icon: const Icon(Icons.casino_outlined),
                tooltip: 'Друг рандом рецепт',
                onPressed: _reload,
              ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            titlePadding:
                const EdgeInsetsDirectional.only(start: 56, end: 104, bottom: 14),
            title: Text(
              meal.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
              ),
            ),
            background: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(meal.thumbnail),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black38, Colors.transparent, Colors.black87],
                      stops: [0, 0.4, 1],
                    ),
                  ),
                ),
              ],
            ),
          ),
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (widget.isRandom)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '🎲 Рецепт на денот',
                    style: textTheme.labelLarge?.copyWith(color: colors.primary),
                  ),
                ),
              Text(
                meal.name,
                style: textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (meal.category.isNotEmpty)
                    Chip(
                      avatar: const Icon(Icons.restaurant_menu, size: 18),
                      label: Text(meal.category),
                    ),
                  if (meal.area.isNotEmpty)
                    Chip(
                      avatar: const Icon(Icons.public, size: 18),
                      label: Text(meal.area),
                    ),
                  for (final tag in meal.tags) Chip(label: Text('#$tag')),
                ],
              ),
              if (meal.youtubeUrl != null) ...[
                const SizedBox(height: 16),
                _YoutubeButton(url: meal.youtubeUrl!),
              ],
              const SizedBox(height: 24),
              _SectionTitle(
                icon: Icons.shopping_basket_outlined,
                text: 'Состојки (${meal.ingredients.length})',
              ),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    children: [
                      for (var i = 0; i < meal.ingredients.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        IngredientTile(ingredient: meal.ingredients[i]),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle(
                icon: Icons.menu_book_outlined,
                text: 'Инструкции',
              ),
              const SizedBox(height: 8),
              if (steps.isEmpty)
                const Text('Нема инструкции за овој рецепт.')
              else
                for (var i = 0; i < steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: colors.primaryContainer,
                          child: Text(
                            '${i + 1}',
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            steps[i],
                            style: textTheme.bodyMedium?.copyWith(height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SectionTitle({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, color: colors.primary),
        const SizedBox(width: 8),
        Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _YoutubeButton extends StatelessWidget {
  final String url;

  const _YoutubeButton({required this.url});

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(url);
    var ok = false;
    if (uri != null) {
      try {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        ok = false;
      }
    }
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не може да се отвори YouTube линкот.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFE62117),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () => _open(context),
          icon: const Icon(Icons.play_circle_fill),
          label: const Text('Гледај на YouTube'),
        ),
        const SizedBox(height: 4),
        SelectableText(
          url,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
