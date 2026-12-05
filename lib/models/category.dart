/// One meal category from TheMealDB (for example "Seafood").
class Category {
  final String id;
  final String name;
  final String thumbnail;
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  /// Builds a Category from one item of the `categories` list in the API response.
  /// `?.toString() ?? ''` keeps the app safe when a field is missing or null.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory']?.toString() ?? '',
      name: json['strCategory']?.toString() ?? 'Unknown',
      thumbnail: json['strCategoryThumb']?.toString() ?? '',
      description: json['strCategoryDescription']?.toString() ?? '',
    );
  }
}
