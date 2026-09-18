// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../services/report_service.dart';
import 'add_transaction_screen.dart';
import 'categories_screen.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int) navigateTo;
  const DashboardScreen({super.key, required this.navigateTo});

  static final _moneyFmt =
      NumberFormat.currency(symbol: '₹', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: ValueListenableBuilder<Box<TransactionModel>>(
          valueListenable: Hive.box<TransactionModel>('transactions').listenable(),
          builder: (context, box, _) {
            final transactions = box.values.toList();
            final totalBalance = ReportService.balance(transactions);
            final monthlyNet = ReportService.monthlyNet(transactions);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome Back 👋",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Your Financial Overview",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Balance Card
                  _buildAnimatedCard(
                    context,
                    title: "Total Balance",
                    amount: _moneyFmt.format(totalBalance),
                    color1: Colors.teal,
                    color2: Colors.greenAccent,
                  ),
                  const SizedBox(height: 20),
                  // Chart Preview
                  _buildChartPreview(monthlyNet),
                  const SizedBox(height: 20),
                  // Quick Actions
                  Text(
                    "Quick Actions",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildActionButton(
                        context,
                        icon: Icons.add_circle,
                        label: "Add Transaction",
                        color: Colors.teal,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AddTransactionScreen())),
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.pie_chart,
                        label: "View Reports",
                        color: Colors.deepOrange,
                        onTap: () => navigateTo(2), // Navigate to Reports tab
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.category,
                        label: "Categories",
                        color: Colors.blueAccent,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CategoriesScreen())),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAnimatedCard(
    BuildContext context, {
    required String title,
    required String amount,
    required Color color1,
    required Color color2,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [color1, color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color1.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const Spacer(),
          Text(
            amount,
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, size: 28, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildChartPreview(Map<String, double> monthlyNet) {
    final spots = <FlSpot>[];
    final monthKeys = monthlyNet.keys.toList();
    for (int i = 0; i < monthKeys.length; i++) {
      spots.add(FlSpot(i.toDouble(), monthlyNet[monthKeys[i]] ?? 0.0));
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              color: Colors.teal,
              barWidth: 3,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    Colors.teal.withOpacity(0.3),
                    Colors.teal.withOpacity(0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              spots: spots.isNotEmpty ? spots : [FlSpot(0, 0)],
            ),
          ],
        ),
      ),
    );
  }
}