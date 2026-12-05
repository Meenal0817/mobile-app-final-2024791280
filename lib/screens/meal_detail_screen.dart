import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';

/// Full recipe of one meal. Receives a [Meal] (maybe only id, name and
/// thumbnail) and loads the full details with lookup.php when needed.
class MealDetailScreen extends StatefulWidget {
  final Meal meal;

  const MealDetailScreen({super.key, required this.meal});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  final FavoritesStorage _storage = FavoritesStorage();

  Meal? _meal; // the full meal, once loaded
  bool _loading = true;
  String? _error;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final favorite = await _storage.isFavorite(widget.meal.id);

    // A saved favorite already has the full recipe, so it works offline too.
    if (widget.meal.hasDetails) {
      if (!mounted) return;
      setState(() {
        _meal = widget.meal;
        _isFavorite = favorite;
        _loading = false;
      });
      return;
    }

    try {
      final full = await _api.fetchMealDetails(widget.meal.id);
      if (!mounted) return;
      setState(() {
        _meal = full;
        _isFavorite = favorite;
        _error = full == null ? 'This recipe could not be found.' : null;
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

  Future<void> _toggleFavorite() async {
    final meal = _meal;
    if (meal == null) return;
    final nowFavorite = await _storage.toggleFavorite(meal);
    if (!mounted) return;
    setState(() => _isFavorite = nowFavorite);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(nowFavorite ? 'Added to favorites' : 'Removed from favorites'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal.name, overflow: TextOverflow.ellipsis),
        actions: [
          if (_meal != null)
            IconButton(
              tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.redAccent : null,
              ),
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final meal = _meal;
    if (_error != null || meal == null) {
      return ErrorView(message: _error ?? 'Something went wrong.', onRetry: _load);
    }

    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            meal.thumbnail,
            width: double.infinity,
            height: 260,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const SizedBox(
              height: 260,
              child: Center(child: Icon(Icons.restaurant, size: 64)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.name, style: textTheme.headlineSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (meal.category.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.category, size: 18),
                        label: Text(meal.category),
                      ),
                    if (meal.area.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.public, size: 18),
                        label: Text(meal.area),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Ingredients', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                for (final item in meal.ingredients)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(child: Text(item)),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Text('Instructions', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(meal.instructions, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
