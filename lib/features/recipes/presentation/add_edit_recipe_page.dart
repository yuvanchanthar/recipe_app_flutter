import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../domain/recipe_entity.dart';
import 'recipe_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';

class AddEditRecipePage extends StatefulWidget {
  final Recipe? recipe; // If null, it's Add mode

  const AddEditRecipePage({super.key, this.recipe});

  @override
  State<AddEditRecipePage> createState() => _AddEditRecipePageState();
}

class _AddEditRecipePageState extends State<AddEditRecipePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _imageUrlController;
  late TextEditingController _ingredientsController;
  late TextEditingController _instructionsController;
  late TextEditingController _cookTimeController;
  String _selectedCategory = 'Dinner';

  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final r = widget.recipe;
    _titleController = TextEditingController(text: r?.title ?? '');
    _imageUrlController = TextEditingController(text: r?.imageUrl ?? ''); // no placeholder if adding
    _ingredientsController = TextEditingController(text: r?.ingredients.join('\n') ?? '');
    _instructionsController = TextEditingController(text: r?.instructions.join('\n') ?? '');
    _cookTimeController = TextEditingController(text: r?.cookTimeMinutes.toString() ?? '30');
    if (r != null) _selectedCategory = r.category;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _imageUrlController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    _cookTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final file = File(image.path);
      final sizeInBytes = await file.length();
      final sizeInMb = sizeInBytes / (1024 * 1024);
      final extension = image.path.split('.').last.toLowerCase();

      if (sizeInMb > 5) {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image is too large. Max 5MB.'), backgroundColor: Colors.red),
          );
        }
        return;
      }

      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
         if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid format. Use JPG/PNG.'), backgroundColor: Colors.red),
          );
        }
        return;
      }

      setState(() {
        _pickedImage = file;
        _imageUrlController.text = image.path; // Update controller too
      });
    }
  }

  Future<void> _saveRecipe() async {
    if (_formKey.currentState!.validate()) {
      final title = _titleController.text.trim();
      final imageUrl = _imageUrlController.text.trim();
      final ingredients = _ingredientsController.text.trim().split('\n').where((e) => e.isNotEmpty).toList();
      final instructions = _instructionsController.text.trim().split('\n').where((e) => e.isNotEmpty).toList();
      final cookTime = int.tryParse(_cookTimeController.text.trim()) ?? 0;

      final newRecipe = Recipe(
        id: widget.recipe?.id ?? DateTime.now().millisecondsSinceEpoch,
        title: title,
        category: _selectedCategory,
        ingredients: ingredients,
        instructions: instructions,
        imageUrl: imageUrl,
        cookTimeMinutes: cookTime,
        rating: widget.recipe?.rating ?? 0.0,
        isAhHoc: true,
      );

      final provider = context.read<RecipeProvider>();
      
      // We must await the provider call to ensure we get the result object
      // ignore: unused_local_variable
      dynamic result; // Using dynamic because we updated provider but this file uses old import context or inferred type. 
                      // Actually provider returns Future<RecipeResult> now.
                      
      // To satisfy type checker without re-analyzing immediately:
      final recipeResult = widget.recipe == null 
          ? await provider.addRecipe(newRecipe, imagePath: _pickedImage?.path) 
          : await provider.updateRecipe(newRecipe, imagePath: _pickedImage?.path);

      if (!mounted) return;

      if (recipeResult.success) {
        // Success
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(recipeResult.message), 
            backgroundColor: Colors.green
          )
        );
        // Return the actual recipe object as requested
        Navigator.pop(context, newRecipe);
      } else {
        // Failure
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(recipeResult.message), // Use EXACT error message from Result
            backgroundColor: Colors.red
          )
        );
        // DO NOT pop
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.recipe == null ? 'Add Recipe' : 'Edit Recipe')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                label: 'Title',
                controller: _titleController,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: ['Breakfast', 'Lunch', 'Dinner', 'Snack']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: _pickedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_pickedImage!, fit: BoxFit.cover),
                        )
                      : (_imageUrlController.text.isNotEmpty && _imageUrlController.text.startsWith('http'))
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                _imageUrlController.text,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('Tap to pick image', style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                ),
              ),
              if (_pickedImage == null && _imageUrlController.text.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0, left: 12),
                  child: Text('Image is required', style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Ingredients (One per line)',
                controller: _ingredientsController,
                keyboardType: TextInputType.multiline,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Instructions (One per line)',
                controller: _instructionsController,
                keyboardType: TextInputType.multiline,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Cook Time (minutes)',
                controller: _cookTimeController,
                keyboardType: TextInputType.number,
                 validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 24),
              Consumer<RecipeProvider>(
                builder: (context, provider, _) {
                  return CustomButton(
                    text: widget.recipe == null ? 'Add Recipe' : 'Update Recipe',
                    isLoading: provider.isLoading,
                    onPressed: _saveRecipe,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
