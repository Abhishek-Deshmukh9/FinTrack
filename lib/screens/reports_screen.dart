import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../services/report_service.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static final _moneyFmt = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 2);

  @override
  Widget build(BuildContext context) {
    final txBox = Hive.box<TransactionModel>('transactions');
    final catBox = Hive.box<CategoryModel>('categories');

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ValueListenableBuilder(
        valueListenable: txBox.listenable(),
        builder: (context, Box<TransactionModel> box, _) {
          final transactions = box.values.toList();

          if (transactions.isEmpty) {
            return const Center(child: Text('No transactions to show.'));
          }

          final income = ReportService.totalIncome(transactions);
          final expense = ReportService.totalExpense(transactions);
          final balance = ReportService.balance(transactions);

          final expenseByCatId = ReportService.expenseByCategory(transactions);
          // Convert category ids to names (if available)
          final Map<String, double> expenseByName = {};
          expenseByCatId.forEach((catId, val) {
            final cat = catBox.get(catId);
            final name = cat?.name ?? catId;
            expenseByName[name] = (expenseByName[name] ?? 0) + val;
          });

          final monthly = ReportService.monthlyNet(transactions, months: 6);
          final monthKeys = monthly.keys.toList();
          final spots = <FlSpot>[];
          for (int i = 0; i < monthKeys.length; i++) {
            spots.add(FlSpot(i.toDouble(), monthly[monthKeys[i]] ?? 0.0));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Summary', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Income: ${_moneyFmt.format(income)}', style: const TextStyle(color: Colors.green)),
                      Text('Expense: ${_moneyFmt.format(expense)}', style: const TextStyle(color: Colors.red)),
                      Text('Net: ${_moneyFmt.format(balance)}'),
                    ])
                  ]),
                ),
              ),
              const SizedBox(height: 12),

              // Pie chart for expense by category
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Expenses by Category', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: expenseByName.isEmpty
                          ? const Center(child: Text('No expenses yet.'))
                          : PieChart(PieChartData(
                              sections: expenseByName.entries.mapIndexed((i, e) {
                                final value = e.value;
                                final color = Colors.primaries[i % Colors.primaries.length];
                                return PieChartSectionData(value: value, color: color, title: e.key, radius: 60, titleStyle: const TextStyle(fontSize: 12, color: Colors.white));
                              }).toList(),
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                            )),
                    ),
                  ]),
                ),
              ),

              const SizedBox(height: 12),

              // Line chart for monthly net
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Monthly net (last 6 months)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 200,
                      child: LineChart(LineChartData(
                        gridData: FlGridData(show: true),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= monthKeys.length) return const SizedBox.shrink();
                            return Text(monthKeys[idx].split(' ').first);
                          })),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
                        ),
                        lineBarsData: [
                          LineChartBarData(spots: spots, isCurved: true, dotData: FlDotData(show: true), barWidth: 3),
                        ],
                      )),
                    ),
                  ]),
                ),
              ),
            ]),
          );
        },
      ),
    );
  }
}

// small helper to get mapIndexed (since we don't import collection)
extension _MapIndexed<E> on Iterable<E> {
  Iterable<T> mapIndexed<T>(T Function(int index, E element) f) sync* {
    int i = 0;
    for (final e in this) {
      yield f(i++, e);
    }
  }
}
