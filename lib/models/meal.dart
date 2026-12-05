/// One meal. The same class is used for the short version returned by
/// filter.php (id, name, thumbnail only) and the full version returned by
/// lookup.php / search.php / random.php.
class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients; // e.g. "3/4 cup soy sauce"

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
  });

  /// True when this meal already has the full recipe (not just the 3 filter fields).
  bool get hasDetails => instructions.isNotEmpty;

  /// Builds a Meal from API JSON, or from our own saved favorite (see [toJson]).
  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];

    if (json['ingredients'] is List) {
      // Our own saved format (favorites): the list is already built.
      for (final item in json['ingredients'] as List) {
        ingredients.add(item.toString());
      }
    } else {
      // API format: 20 separate fields strIngredient1..20 and strMeasure1..20.
      // Unused fields are empty strings or null, so we keep only non-empty ones.
      for (int i = 1; i <= 20; i++) {
        final name = json['strIngredient$i'];
        final measure = json['strMeasure$i'];
        if (name != null && name.toString().trim().isNotEmpty) {
          ingredients.add('${measure ?? ''} $name'.trim());
        }
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Unknown meal',
      thumbnail: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      ingredients: ingredients,
    );
  }

  /// Converts the meal to a Map so it can be saved as JSON in shared_preferences.
  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnail,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'ingredients': ingredients,
    };
  }
}
