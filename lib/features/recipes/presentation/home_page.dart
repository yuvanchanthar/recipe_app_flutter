import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'recipe_provider.dart';
import '../../wishlist/presentation/wishlist_provider.dart';
import '../../../shared/widgets/recipe_card.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../auth/presentation/login_page.dart';
import '../../auth/presentation/intro_page.dart';
import 'recipe_detail_page.dart';
import 'add_edit_recipe_page.dart';
import '../../wishlist/presentation/wishlist_page.dart';
import 'search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().fetchRecipes();
      context.read<WishlistProvider>().loadWishlist();
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good Morning,';
    } else if (hour >= 12 && hour < 17) {
      return 'Good Afternoon,';
    } else if (hour >= 17 && hour < 21) {
      return 'Good Evening,';
    } else {
      return 'Good Night,';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_getGreeting(), style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const Text('What do you want to cook?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchPage()));
            },
            icon: const Icon(Icons.search),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
               showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context); // Close dialog
                        await context.read<AuthProvider>().logout();
                         if (context.mounted) {
                           // Remove all routes and push IntroPage (was LoginPage in old code)
                           Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const IntroPage()),
                            (route) => false
                          );
                         }
                      },
                      child: const Text('Logout', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<RecipeProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
             return const Center(child: CircularProgressIndicator());
          }

          if (provider.fetchError != null && provider.recipes.isEmpty) {
             // Only show full screen error if we have NO recipes.
             // If we have recipes but fetch failed (e.g. offline refresh), show snackbar instead?
             // For now, adhering to "failure safety": show last known list. 
             // If empty, show error.
             return Center(child: Text(provider.fetchError!));
          }

          return RefreshIndicator(
            onRefresh: () async => await provider.fetchRecipes(),
            child: Column(
              children: [
                // Categories
                SizedBox(
                  height: 60,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    children: ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snack']
                        .map((cat) => Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: provider.selectedCategory == cat,
                                onSelected: (selected) {
                                  if (selected) provider.selectCategory(cat);
                                },
                                selectedColor: Theme.of(context).primaryColor,
                                labelStyle: TextStyle(
                                  color: provider.selectedCategory == cat ? Colors.white : Colors.black,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                // List
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: provider.filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = provider.filteredRecipes[index];
                      return RecipeCard(
                        recipe: recipe,
                        margin: EdgeInsets.zero,
                        onTap: () async {
                          final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)));
                          if (result == true && context.mounted) {
                             context.read<RecipeProvider>().fetchRecipes();
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditRecipePage()));
          
          // Result might be 'true' (from old code) or Recipe object (from new code)
          // Since provider ALREADY added to list, we don't need to do anything!
          // We DO NOT refetch.
          if (result != null && context.mounted) {
            // Optional: Scroll to top? Show snackbar?
            // "Home page MUST NEVER show 'failed to add recipe'"
            // "Do NOT refetch entire list"
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
