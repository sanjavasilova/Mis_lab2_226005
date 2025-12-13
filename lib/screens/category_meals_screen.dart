import 'package:flutter/material.dart';

import '../models/meal_summary.dart';
import '../services/meal_api_service.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_grid_tile.dart';
import 'meal_detail_screen.dart';

class CategoryMealsScreen extends StatefulWidget {
  final String categoryName;

  const CategoryMealsScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<CategoryMealsScreen> createState() => _CategoryMealsScreenState();
}

class _CategoryMealsScreenState extends State<CategoryMealsScreen> {
  final TheMealDbService _api = TheMealDbService();
  final TextEditingController _searchController = TextEditingController();

  List<MealSummary> _meals = [];
  List<MealSummary> _searchResults = [];
  bool _loading = true;
  bool _searching = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final items = await _api.fetchMealsByCategory(widget.categoryName);
      setState(() {
        _meals = items;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading meals:\n$e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _onSearchChanged(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      setState(() {
        _searchResults = [];
        _searching = false;
      });
      return;
    }
    setState(() {
      _searching = true;
    });
    try {
      final results = await _api.searchMeals(q);
      final filtered = results
          .where((m) => (m.category ?? '').toLowerCase() ==
              widget.categoryName.toLowerCase())
          .toList();
      setState(() {
        _searchResults = filtered;
      });
    } finally {
      setState(() {
        _searching = false;
      });
    }
  }

  List<MealSummary> get _displayed {
    if (_searchController.text.trim().isEmpty) return _meals;
    if (_searchResults.isEmpty && !_searching) {
      final q = _searchController.text.trim().toLowerCase();
      return _meals
          .where((m) => m.name.toLowerCase().contains(q))
          .toList();
    }
    return _searchResults;
  }

  Future<void> _openRandom() async {
    final meal = await _api.fetchRandomMeal();
    if (!mounted) return;
    if (meal == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(mealId: meal.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context);
    return AnimatedBuilder(
      animation: favorites,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.categoryName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                onPressed: _openRandom,
                tooltip: 'Random Recipe',
                icon: const Icon(Icons.shuffle_rounded),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _load,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Search meals in ${widget.categoryName}...',
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ),
                if (_searching)
                  const LinearProgressIndicator(minHeight: 2),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error.isNotEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.error_outline_rounded,
                                      size: 64,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      _error,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    ElevatedButton.icon(
                                      onPressed: _load,
                                      icon: const Icon(Icons.refresh_rounded),
                                      label: const Text('Try Again'),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                          vertical: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : _displayed.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.restaurant_menu_rounded,
                                        size: 64,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No meals found',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 0.85,
                                  ),
                                  itemCount: _displayed.length,
                                  itemBuilder: (context, index) {
                                    final meal = _displayed[index];
                                    return MealGridTile(
                                      meal: meal,
                                      isFavorite: favorites.isFavorite(meal.id),
                                      onFavoriteToggle: () =>
                                          favorites.toggle(meal),
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => MealDetailScreen(
                                              mealId: meal.id,
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


