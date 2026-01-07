import 'package:hive/hive.dart';

part 'recipe_entity.g.dart';

@HiveType(typeId: 1)
class Recipe {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String description; // Description or just name extension
  @HiveField(3)
  final String category; // Breakfast, Lunch, Dinner, Snack
  @HiveField(4)
  final List<String> ingredients;
  @HiveField(5)
  final List<String> instructions; // Steps
  @HiveField(6)
  final String imageUrl;
  @HiveField(7)
  final double rating;
  @HiveField(8)
  final int cookTimeMinutes;
  @HiveField(9)
  final bool isAhHoc; // If added locally

  Recipe({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    required this.ingredients,
    required this.instructions,
    required this.imageUrl,
    this.rating = 4.5,
    required this.cookTimeMinutes,
    this.isAhHoc = false,
  });
}
