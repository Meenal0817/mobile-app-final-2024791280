import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

/// Tab 2: type a meal name and see the matching meals.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _api = MealApi();
  final TextEditingController _controller = TextEditingController();

  List<Meal> _results = [];
  bool _loading = false;
  bool _searched = false; // true after the first search
  String? _error;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search([String? text]) async {
    final query = (text ?? _controller.text).trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _error = null;
      _lastQuery = query;
    });

    try {
      final meals = await _api.searchMeals(query);
      if (!mounted) return;
      setState(() {
        _results = meals;
        _searched = true;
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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Search meals, e.g. chicken',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: _search,
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
            ),
          ),
        ),
        Expanded(child: _buildResults()),
      ],
    );
  }

  Widget _buildResults() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: () => _search(_lastQuery));
    }
    if (!_searched) {
      return const Center(child: Text('Type a meal name to start searching.'));
    }
    if (_results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text.rich(
            TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [
                const TextSpan(text: 'no meal match '),
                TextSpan(
                  text: _lastQuery,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final meal = _results[index];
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
