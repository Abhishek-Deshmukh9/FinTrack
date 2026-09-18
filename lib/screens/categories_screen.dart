// lib/screens/categories_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/category_model.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  Color _selectedColor = Colors.blue;
  IconData _selectedIcon = Icons.star;

  Future<void> _showAddCategoryDialog() async {
    await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Add New Category'),
            content: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Category Name'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Name required' : null,
                  ),
                  const SizedBox(height: 10),
                  // Simple color & icon pickers for demonstration
                  const Text('Select Color & Icon (basic)'),
                  Wrap(
                    spacing: 10,
                    children: [
                      ...Colors.primaries.map((color) => GestureDetector(
                          onTap: () => setState(() => _selectedColor = color),
                          child: CircleAvatar(backgroundColor: color, radius: 15))),
                    ],
                  )
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              TextButton(onPressed: _saveCategory, child: const Text('Save')),
            ],
          );
        });
  }
  
  void _saveCategory() {
    if (!_formKey.currentState!.validate()) return;
    
    final catBox = Hive.box<CategoryModel>('categories');
    final newCategory = CategoryModel(
      id: const Uuid().v4(), 
      name: _nameCtrl.text.trim(), 
      colorValue: _selectedColor.value, 
      iconCodePoint: _selectedIcon.codePoint
    );
    catBox.put(newCategory.id, newCategory);
    
    _nameCtrl.clear();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Categories')),
      body: ValueListenableBuilder<Box<CategoryModel>>(
        valueListenable: Hive.box<CategoryModel>('categories').listenable(),
        builder: (context, box, _) {
          final categories = box.values.toList();
          if (categories.isEmpty) {
            return const Center(child: Text("No categories found."));
          }
          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: cat.color.withOpacity(0.2),
                  child: Icon(cat.icon, color: cat.color),
                ),
                title: Text(cat.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => box.delete(cat.key),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}