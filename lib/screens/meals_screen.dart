import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal_category.dart';
import '../models/meal_summary.dart';
import '../services/meal_api_service.dart';
import '../widgets/favorites_app_bar_button.dart';
import '../widgets/meal_grid.dart';
import '../widgets/random_meal_button.dart';
import '../widgets/search_field.dart';
import '../widgets/status_views.dart';

/// Екран со јадења од избрана категорија (grid) и пребарување.
class MealsScreen extends StatefulWidget {
  final MealCategory category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _api = MealApiService.instance;

  // Сите јадења од категоријата (filter.php).
  List<MealSummary> _meals = [];
  bool _loading = true;
  String? _error;

  // Пребарување (search.php), филтрирано на тековната категорија.
  String _query = '';
  List<MealSummary>? _searchResults;
  bool _searching = false;
  String? _searchError;
  Timer? _debounce;
  int _searchRequestId = 0;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meals = await _api.fetchMealsByCategory(widget.category.name);
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    setState(() => _query = query);

    if (query.isEmpty) {
      _searchRequestId++; // поништи ги старите барања
      setState(() {
        _searchResults = null;
        _searching = false;
        _searchError = null;
      });
      return;
    }

    setState(() => _searching = true); // спинер додека чекаме debounce
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(query));
  }

  Future<void> _search(String query) async {
    final requestId = ++_searchRequestId;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final results = await _api.searchMeals(query);
      if (!mounted || requestId != _searchRequestId) return;
      final category = widget.category.name.toLowerCase();
      setState(() {
        // search.php бара низ сите категории – ги задржуваме само од избраната.
        _searchResults = results
            .where((m) => m.category.toLowerCase() == category)
            .map((m) => m.toSummary())
            .toList();
        _searching = false;
      });
    } catch (e) {
      if (!mounted || requestId != _searchRequestId) return;
      setState(() {
        _searchError = e.toString();
        _searching = false;
      });
    }
  }

  String? get _currentError => _query.isEmpty ? _error : _searchError;

  Widget _buildBody() {
    if (_loading || _searching) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _currentError;
    if (error != null) {
      return ErrorView(
        message: error,
        onRetry: _query.isEmpty ? _loadMeals : () => _search(_query),
      );
    }

    final meals = _query.isEmpty ? _meals : (_searchResults ?? const []);
    if (meals.isEmpty) {
      return EmptyView(
        message: _query.isEmpty
            ? 'Нема јадења во оваа категорија.'
            : 'Нема јадења од „${widget.category.name}“ за „$_query“.',
      );
    }

    return MealGrid(meals: meals);
  }

  @override
  Widget build(BuildContext context) {
    final count =
        _query.isEmpty ? _meals.length : (_searchResults?.length ?? 0);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: const [FavoritesAppBarButton(), RandomMealButton()],
      ),
      body: Column(
        children: [
          SearchField(
            hintText: 'Пребарај во ${widget.category.name}…',
            onChanged: _onQueryChanged,
          ),
          if (!_loading && !_searching && _currentError == null && count > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '$count ${count == 1 ? 'јадење' : 'јадења'}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
