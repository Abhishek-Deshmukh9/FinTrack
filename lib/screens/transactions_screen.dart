// lib/screens/transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Transactions"),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Box<TransactionModel>>(
        valueListenable: Hive.box<TransactionModel>('transactions').listenable(),
        builder: (context, box, _) {
          if (box.values.isEmpty) {
            return const Center(child: Text("No transactions yet. Add one!"));
          }

          // Create a mutable copy and sort it
          final transactions = box.values.toList();
          transactions.sort((a, b) => b.date.compareTo(a.date));

          final categoryBox = Hive.box<CategoryModel>('categories');

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final tx = transactions[index];
              final category = categoryBox.get(tx.categoryId);
              return TransactionTile(
                txKey: tx.key, // Use the Hive key for deletion
                transaction: tx,
                category: category,
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}