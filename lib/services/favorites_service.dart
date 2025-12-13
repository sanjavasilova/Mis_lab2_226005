import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal_detail.dart';
import '../models/meal_summary.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController();

  static const _storageKey = 'favorite_meals_v1';
  final Map<String, MealSummary> _favorites = {};

  List<MealSummary> get items => _favorites.values.toList(growable: false);

  bool isFavorite(String mealId) => _favorites.containsKey(mealId);

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey) ?? [];
    _favorites.clear();
    for (final raw in stored) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final summary = MealSummary(
          id: (map['id'] ?? '').toString(),
          name: (map['name'] ?? '').toString(),
          thumbnailUrl: (map['thumbnailUrl'] ?? '').toString(),
          category: (map['category'] ?? '').toString().isEmpty
              ? null
              : (map['category'] ?? '').toString(),
        );
        _favorites[summary.id] = summary;
      } catch (_) {
      }
    }
    notifyListeners();
  }

  Future<void> toggle(MealSummary meal) async {
    if (isFavorite(meal.id)) {
      _favorites.remove(meal.id);
    } else {
      _favorites[meal.id] = meal;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> toggleFromDetail(MealDetail detail) async {
    final summary = MealSummary(
      id: detail.id,
      name: detail.name,
      thumbnailUrl: detail.thumbnailUrl,
      category: detail.category,
    );
    await toggle(summary);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _favorites.values
        .map(
          (m) => jsonEncode({
            'id': m.id,
            'name': m.name,
            'thumbnailUrl': m.thumbnailUrl,
            'category': m.category,
          }),
        )
        .toList(growable: false);
    await prefs.setStringList(_storageKey, encoded);
  }
}

class FavoritesScope extends InheritedNotifier<FavoritesController> {
  const FavoritesScope({
    super.key,
    required FavoritesController controller,
    required super.child,
  }) : super(notifier: controller);

  static FavoritesController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<FavoritesScope>();
    assert(scope != null, 'FavoritesScope not found in context');
    return scope!.notifier!;
  }

  @override
  bool updateShouldNotify(
    covariant InheritedNotifier<FavoritesController> oldWidget,
  ) {
    return oldWidget.notifier != notifier;
  }
}

