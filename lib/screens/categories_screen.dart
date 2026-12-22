import 'package:flutter/material.dart';

import '../models/meal_category.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/favorites_app_bar_button.dart';
import '../widgets/random_meal_button.dart';
import '../widgets/search_field.dart';
import '../widgets/status_views.dart';
import 'meals_screen.dart';
import 'reminder_settings_screen.dart';

/// Почетен екран – листа од категории со пребарување.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _api = MealApiService.instance;
  late Future<List<MealCategory>> _categoriesFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _api.fetchCategories();
  }

  Future<void> _reload() async {
    final future = _api.fetchCategories();
    setState(() => _categoriesFuture = future);
    await future.catchError((_) => <MealCategory>[]);
  }

  List<MealCategory> _filter(List<MealCategory> categories) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return categories;
    return categories
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.description.toLowerCase().contains(q))
        .toList();
  }

  void _openCategory(MealCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MealsScreen(category: category)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории на јадења'),
        actions: [
          const FavoritesAppBarButton(),
          const RandomMealButton(),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Нотификации',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ReminderSettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hintText: 'Пребарај категории…',
            onChanged: (value) => setState(() => _query = value),
          ),
          Expanded(
            child: FutureBuilder<List<MealCategory>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: snapshot.error.toString(),
                    onRetry: _reload,
                  );
                }

                final categories = _filter(snapshot.data ?? []);
                if (categories.isEmpty) {
                  return EmptyView(
                    message: 'Нема категории што одговараат на „$_query“.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 16),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return CategoryCard(
                        category: category,
                        onTap: () => _openCategory(category),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
