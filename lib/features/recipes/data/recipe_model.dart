import '../domain/recipe_entity.dart';

class RecipeModel extends Recipe {
  RecipeModel({
    required super.id,
    required super.title,
    required super.category,
    required super.ingredients,
    required super.instructions,
    required super.imageUrl,
    required super.rating,
    required super.cookTimeMinutes,
    super.description,
    super.isAhHoc,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    // Handling dummyjson structure
    List<String> meals = json['mealType'] != null ? List<String>.from(json['mealType']) : [];
    String cat = meals.isNotEmpty ? meals.first : 'Dinner';
    
    // Normalize category
    if (cat.contains('Breakfast')) cat = 'Breakfast';
    else if (cat.contains('Lunch')) cat = 'Lunch';
    else if (cat.contains('Snack')) cat = 'Snack';
    else cat = 'Dinner';

    return RecipeModel(
      id: json['id'],
      title: json['name'] ?? 'Untitled Recipe',
      category: cat,
      ingredients: List<String>.from(json['ingredients'] ?? []),
      instructions: List<String>.from(json['instructions'] ?? []),
      imageUrl: json['image'] ?? 'https://via.placeholder.com/150',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
      cookTimeMinutes: json['cookTimeMinutes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': title,
      'mealType': [category],
      'ingredients': ingredients,
      'instructions': instructions,
      'image': imageUrl,
      'rating': rating,
      'cookTimeMinutes': cookTimeMinutes,
    };
  }
}
