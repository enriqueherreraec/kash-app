import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/home_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/stats_screen.dart';

import 'screens/expenses_screen.dart' as expenses;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_ES', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App Gastos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: const Color(0xFFF7F3FF),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/add': (context) => const AddExpenseScreen(),
        '/expenses': (context) => const expenses.ExpensesScreen(),
        '/categories': (context) => const CategoriesScreen(),
        '/stats': (context) => const StatsScreen(),
      },
    );
  }
}
