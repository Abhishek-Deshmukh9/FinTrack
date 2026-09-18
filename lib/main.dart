// lib/main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animations/animations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/category_model.dart';
import 'models/transaction_model.dart';
import 'screens/dashboard_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/profile_screen.dart';
import 'utils/default_data.dart';

Future<void> main() async {
  // Ensure Flutter is ready
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(CategoryModelAdapter());
  Hive.registerAdapter(TransactionModelAdapter());

  // Open Hive Boxes
  final categoryBox = await Hive.openBox<CategoryModel>('categories');
  await Hive.openBox<TransactionModel>('transactions');

  // Seed default categories if the box is empty
  if (categoryBox.isEmpty) {
    final defaultCategories = DefaultData.getDefaultCategories();
    for (var cat in defaultCategories) {
      await categoryBox.put(cat.id, cat);
    }
  }

  runApp(const FinanceManagerApp());
}

class FinanceManagerApp extends StatefulWidget {
  const FinanceManagerApp({super.key});

  @override
  State<FinanceManagerApp> createState() => _FinanceManagerAppState();
}

class _FinanceManagerAppState extends State<FinanceManagerApp> {
  int _currentIndex = 0;

  // Use late to initialize it in initState
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    // Initialize the screens list here where setState is available
    _screens = [
      DashboardScreen(navigateTo: (index) {
        setState(() {
          _currentIndex = index;
        });
      }),
      const TransactionsScreen(),
      const ReportsScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Finance Manager',
      // Light Theme with ColorScheme
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
      ),
      // Dark Theme with ColorScheme
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: Scaffold(
        body: PageTransitionSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (child, animation, secondaryAnimation) =>
              FadeThroughTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            child: child,
          ),
          // Use a key to ensure the widget updates correctly when the index changes
          child: KeyedSubtree(
            key: ValueKey<int>(_currentIndex),
            child: _screens[_currentIndex],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          height: 70,
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt),
              label: 'Transactions',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}