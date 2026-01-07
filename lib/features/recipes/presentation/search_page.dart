import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'recipe_provider.dart';
import 'recipe_detail_page.dart';
import '../../../../shared/widgets/recipe_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    // Reset search when leaving the page to restore Home Page state
    // We defer this slightly to avoid ui jump during pop animation if possible, 
    // or just accept it. Safe to do here.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
     // Access provider but don't listen in build method for logic, only in Widgets
    return PopScope(
      onPopInvoked: (didPop) {
        if (didPop) {
           context.read<RecipeProvider>().searchRecipes('');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _searchController,
            autofocus: true,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              hintText: 'Search recipes...',
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.grey),
            ),
            onChanged: (value) {
              context.read<RecipeProvider>().searchRecipes(value);
            },
          ),
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.black),
          elevation: 1,
        ),
        body: Consumer<RecipeProvider>(
          builder: (context, provider, child) {
            final recipes = provider.filteredRecipes;
      
            if (recipes.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.search_off, size: 80, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      _searchController.text.isEmpty ? 'Start typing to search' : 'No recipes found',
                      style: const TextStyle(color: Colors.grey, fontSize: 18),
                    ),
                  ],
                ),
              );
            }
      
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RecipeDetailPage(recipe: recipe),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
