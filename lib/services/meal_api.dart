import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

/// Thrown when a request fails. [message] is safe to show to the user.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// All TheMealDB calls live here, never inside widget code.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// Sends a GET request and returns the decoded JSON map.
  /// Every failure (no internet, timeout, bad status, bad JSON) becomes an
  /// [ApiException] with a readable message, so screens only catch one type.
  Future<Map<String, dynamic>> _getJson(String path) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl$path'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw ApiException('Server error (${response.statusCode}). Please try again.');
      }
      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response from the server.');
      }
      return data;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('The request timed out. Check your connection.');
    } on http.ClientException {
      throw const ApiException('No internet connection.');
    } on FormatException {
      throw const ApiException('Could not read the server response.');
    } catch (_) {
      throw const ApiException('Something went wrong. Please try again.');
    }
  }

  /// Turns data['meals'] into a list of meals. The API returns
  /// {"meals": null} when nothing is found, so null becomes an empty list.
  List<Meal> _parseMeals(Map<String, dynamic> data) {
    final list = data['meals'];
    if (list == null || list is! List) return [];
    return list
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('/categories.php');
    final list = data['categories'];
    if (list == null || list is! List) return [];
    return list
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Short meals (id, name, thumbnail) of one category.
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _getJson('/filter.php?c=${Uri.encodeQueryComponent(category)}');
    return _parseMeals(data);
  }

  /// Full recipe of one meal, or null if the id does not exist.
  Future<Meal?> fetchMealDetails(String id) async {
    final data = await _getJson('/lookup.php?i=$id');
    final meals = _parseMeals(data);
    return meals.isEmpty ? null : meals.first;
  }

  Future<List<Meal>> searchMeals(String query) async {
    final data = await _getJson('/search.php?s=${Uri.encodeQueryComponent(query)}');
    return _parseMeals(data);
  }

  /// Bonus: one random full meal.
  Future<Meal?> fetchRandomMeal() async {
    final data = await _getJson('/random.php');
    final meals = _parseMeals(data);
    return meals.isEmpty ? null : meals.first;
  }
}
