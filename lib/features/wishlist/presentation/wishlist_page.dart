import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../recipes/presentation/recipe_provider.dart';
import '../../recipes/presentation/recipe_detail_page.dart';
import '../../../shared/widgets/recipe_card.dart';
import 'wishlist_provider.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: Consumer2<WishlistProvider, RecipeProvider>(
        builder: (context, wishlistProvider, recipeProvider, _) {
          final wishlistedRecipes = recipeProvider.recipes
              .where((r) => wishlistProvider.wishlistIds.contains(r.id))
              .toList();

          if (wishlistedRecipes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No favorites yet!', style: TextStyle(color: Colors.grey, fontSize: 18)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: wishlistedRecipes.length,
            itemBuilder: (context, index) {
              final recipe = wishlistedRecipes[index];
              return RecipeCard(
                recipe: recipe,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
