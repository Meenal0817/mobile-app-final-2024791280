import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Saves favorite meals on the device with shared_preferences.
/// The whole list is stored as a list of JSON strings under one key.
class FavoritesStorage {
  static const String _key = 'favorite_meals';

  /// Increases every time favorites change. The Favorites tab listens to it
  /// so it refreshes even though the tab stays alive in the background.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  Future<List<Meal>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];
    final meals = <Meal>[];
    for (final text in saved) {
      try {
        meals.add(Meal.fromJson(jsonDecode(text) as Map<String, dynamic>));
      } catch (_) {
        // Skip a corrupted entry instead of crashing the app.
      }
    }
    return meals;
  }

  Future<bool> isFavorite(String id) async {
    final meals = await loadFavorites();
    return meals.any((m) => m.id == id);
  }

  /// Adds the meal if it is not saved, removes it if it is.
  /// Returns true when the meal is a favorite after the call.
  Future<bool> toggleFavorite(Meal meal) async {
    final prefs = await SharedPreferences.getInstance();
    final meals = await loadFavorites();
    final exists = meals.any((m) => m.id == meal.id);
    if (exists) {
      meals.removeWhere((m) => m.id == meal.id);
    } else {
      meals.add(meal);
    }
    await prefs.setStringList(
      _key,
      meals.map((m) => jsonEncode(m.toJson())).toList(),
    );
    changes.value++;
    return !exists;
  }
}
