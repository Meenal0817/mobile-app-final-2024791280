import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

/// Tab 3: all saved meals, read from shared_preferences.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _storage = FavoritesStorage();
  List<Meal> _favorites = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    // Reload whenever a heart icon is toggled anywhere in the app.
    FavoritesStorage.changes.addListener(_load);
  }

  @override
  void dispose() {
    FavoritesStorage.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final meals = await _storage.loadFavorites();
    if (!mounted) return;
    setState(() {
      _favorites = meals;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_favorites.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No favorites yet.\nTap the heart on a recipe to save it.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: _favorites.length,
      itemBuilder: (context, index) {
        final meal = _favorites[index];
        return MealCard(
          meal: meal,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)),
          ),
        );
      },
    );
  }
}
