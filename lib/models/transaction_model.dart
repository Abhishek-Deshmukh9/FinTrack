// lib/models/transaction_model.dart
import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 2)
class TransactionModel extends HiveObject {
  @HiveField(0)
  String id;

  // Added this field
  @HiveField(1)
  String title;

  @HiveField(2)
  String categoryId;

  @HiveField(3)
  double amount;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  bool isIncome;

  TransactionModel({
    required this.id,
    required this.title, // Added to constructor
    required this.categoryId,
    required this.amount,
    required this.date,
    required this.isIncome,
  });
}