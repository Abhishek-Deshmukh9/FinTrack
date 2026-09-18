import 'package:hive/hive.dart';
import '../models/transaction_model.dart';

class TransactionService {
  static const String _transactionBoxName = 'transactions';

  /// Open Hive box
  static Future<Box<TransactionModel>> _openBox() async {
    return await Hive.openBox<TransactionModel>(_transactionBoxName);
  }

  /// Add new transaction
  static Future<void> addTransaction(TransactionModel transaction) async {
    final box = await _openBox();
    await box.add(transaction);
  }

  /// Get all transactions
  static Future<List<TransactionModel>> getTransactions() async {
    final box = await _openBox();
    return box.values.toList();
  }

  /// Delete transaction
  static Future<void> deleteTransaction(int key) async {
    final box = await _openBox();
    await box.delete(key);
  }

  /// Clear all transactions
  static Future<void> clearAll() async {
    final box = await _openBox();
    await box.clear();
  }
}
