// lib/widgets/transaction_tile.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class TransactionTile extends StatelessWidget {
  final dynamic txKey; // key in Hive box
  final TransactionModel transaction;
  final CategoryModel? category;

  const TransactionTile({
    super.key,
    required this.txKey,
    required this.transaction,
    this.category,
  });

  static final _moneyFmt =
      NumberFormat.currency(symbol: '₹ ', decimalDigits: 2);

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );

    if (confirmed == true) {
      final box = Hive.box<TransactionModel>('transactions');
      await box.delete(txKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = category?.color ?? Colors.grey;
    final icon = category?.icon ?? Icons.category;
    final subtitle = DateFormat.yMMMd().format(transaction.date);
    final amtStr = _moneyFmt.format(transaction.amount);
    final sign = transaction.isIncome ? '+ ' : '- ';
    final amtStyle = TextStyle(
        color: transaction.isIncome ? Colors.green : Colors.red,
        fontWeight: FontWeight.bold);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color, size: 20)),
        title: Text(transaction.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(sign + amtStr, style: amtStyle),
          const SizedBox(width: 8),
          IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => _confirmDelete(context),
              tooltip: 'Delete'),
        ]),
        onTap: () {
          // Optionally show details or edit
          showDialog(
              context: context,
              builder: (_) => AlertDialog(
                      title: Text('Details'),
                      content: Text(
                          'Title: ${transaction.title}\nAmount: $amtStr\nDate: $subtitle\nCategory: ${category?.name ?? transaction.categoryId}'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'))
                      ]));
        },
      ),
    );
  }
}