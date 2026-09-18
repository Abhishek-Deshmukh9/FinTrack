import 'package:hive/hive.dart';
import '../models/category_model.dart';

class CategoryService {
  static const String _categoryBoxName = 'categories';

  /// Open Hive box
  static Future<Box<CategoryModel>> _openBox() async {
    return await Hive.openBox<CategoryModel>(_categoryBoxName);
  }

  /// Add new category
  static Future<void> addCategory(CategoryModel category) async {
    final box = await _openBox();
    await box.add(category);
  }

  /// Get all categories
  static Future<List<CategoryModel>> getCategories() async {
    final box = await _openBox();
    return box.values.toList();
  }

  /// Delete category
  static Future<void> deleteCategory(int key) async {
    final box = await _openBox();
    await box.delete(key);
  }

  /// Clear all categories
  static Future<void> clearAll() async {
    final box = await _openBox();
    await box.clear();
  }
}
