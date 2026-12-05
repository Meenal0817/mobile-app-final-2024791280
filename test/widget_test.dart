import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/meal.dart';

void main() {
  test('Meal.fromJson keeps only non-empty ingredients', () {
    final meal = Meal.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strIngredient1': 'soy sauce',
      'strMeasure1': '3/4 cup',
      'strIngredient2': 'water',
      'strMeasure2': '1/2 cup',
      'strIngredient3': '',
      'strMeasure3': '',
      'strIngredient4': null,
    });
    expect(meal.ingredients, ['3/4 cup soy sauce', '1/2 cup water']);
  });

  test('Meal survives toJson / fromJson (favorites storage)', () {
    const meal = Meal(
      id: '1',
      name: 'Test',
      thumbnail: 'x',
      instructions: 'Cook.',
      ingredients: ['1 egg'],
    );
    final copy = Meal.fromJson(meal.toJson());
    expect(copy.name, 'Test');
    expect(copy.ingredients, ['1 egg']);
    expect(copy.hasDetails, isTrue);
  });
}
