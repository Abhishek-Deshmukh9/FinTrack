// lib/services/report_service.dart
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

class ReportService {
  /// Total income (sum of amounts where isIncome == true)
  static double totalIncome(List<TransactionModel> transactions) {
    return transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Total expense (sum of amounts where isIncome == false)
  static double totalExpense(List<TransactionModel> transactions) {
    return transactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Net balance = income - expense
  static double balance(List<TransactionModel> transactions) {
    return totalIncome(transactions) - totalExpense(transactions);
  }

  /// Group expenses by categoryId (or categoryName if categoryLookup provided and useNames==true).
  ///
  /// - transactions : list of TransactionModel
  /// - categoryLookup: optional map categoryId -> categoryName
  /// - useNames: if true and categoryLookup provided, keys will be names; otherwise keys are categoryIds
  static Map<String, double> expenseByCategory(
    List<TransactionModel> transactions, {
    Map<String, String>? categoryLookup,
    bool useNames = false,
  }) {
    final Map<String, double> result = {};
    for (final t in transactions.where((t) => !t.isIncome)) {
      final key = (useNames && categoryLookup != null)
          ? (categoryLookup[t.categoryId] ?? t.categoryId)
          : t.categoryId;
      result[key] = (result[key] ?? 0.0) + t.amount;
    }
    return result;
  }

  /// Group income by categoryId (or categoryName if categoryLookup provided and useNames==true).
  static Map<String, double> incomeByCategory(
    List<TransactionModel> transactions, {
    Map<String, String>? categoryLookup,
    bool useNames = false,
  }) {
    final Map<String, double> result = {};
    for (final t in transactions.where((t) => t.isIncome)) {
      final key = (useNames && categoryLookup != null)
          ? (categoryLookup[t.categoryId] ?? t.categoryId)
          : t.categoryId;
      result[key] = (result[key] ?? 0.0) + t.amount;
    }
    return result;
  }

  /// Monthly net for the last [months] months (including current).
  /// Returns a map keyed by 'MMM yyyy' in chronological order (oldest -> newest).
  static Map<String, double> monthlyNet(
    List<TransactionModel> transactions, {
    int months = 6,
  }) {
    final now = DateTime.now();
    final Map<String, double> buffer = {};

    // prepare keys for the range months (current and backwards)
    for (int i = months - 1; i >= 0; i--) {
      final dt = DateTime(now.year, now.month - i, 1);
      final key = DateFormat('MMM yyyy').format(dt);
      buffer[key] = 0.0;
    }

    for (final t in transactions) {
      final key = DateFormat('MMM yyyy').format(DateTime(t.date.year, t.date.month, 1));
      if (buffer.containsKey(key)) {
        buffer[key] = buffer[key]! + (t.isIncome ? t.amount : -t.amount);
      }
    }

    return buffer; // already in chronological order (oldest->newest)
  }
}
