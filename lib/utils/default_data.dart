// lib/utils/default_data.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/category_model.dart';

class DefaultData {
  static final _uuid = Uuid();

  static List<CategoryModel> getDefaultCategories() {
    return [
      CategoryModel(
          id: _uuid.v4(),
          name: 'Salary',
          colorValue: Colors.green.value,
          iconCodePoint: Icons.monetization_on.codePoint),
      CategoryModel(
          id: _uuid.v4(),
          name: 'Groceries',
          colorValue: Colors.orange.value,
          iconCodePoint: Icons.shopping_cart.codePoint),
      CategoryModel(
          id: _uuid.v4(),
          name: 'Bills',
          colorValue: Colors.red.value,
          iconCodePoint: Icons.receipt.codePoint),
      CategoryModel(
          id: _uuid.v4(),
          name: 'Entertainment',
          colorValue: Colors.blue.value,
          iconCodePoint: Icons.movie.codePoint),
      CategoryModel(
          id: _uuid.v4(),
          name: 'Transport',
          colorValue: Colors.purple.value,
          iconCodePoint: Icons.directions_car.codePoint),
    ];
  }
}