import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> expenses = [];
  List<Map<String, dynamic>> categories = [];
  double total = 0;

  DateTime selectedMonth = DateTime.now();

  final moneyFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  final dateFormat = DateFormat('dd/MM/yyyy');
  final monthFormat = DateFormat('MMMM yyyy', 'es_ES');

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final expensesData = await DBHelper.getExpenses();
    final categoriesData = await DBHelper.getCategories();

    final filteredExpenses = expensesData.where((expense) {
      final date = DateTime.parse(expense['date']);
      return date.month == selectedMonth.month &&
          date.year == selectedMonth.year;
    }).toList();

    filteredExpenses.sort((a, b) {
      final dateA = DateTime.parse(a['date']);
      final dateB = DateTime.parse(b['date']);
      return dateB.compareTo(dateA);
    });

    double sum = 0;
    for (var item in filteredExpenses) {
      sum += item['amount'];
    }

    setState(() {
      expenses = filteredExpenses;
      categories = categoriesData;
      total = sum;
    });
  }

  void previousMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
    });
    loadData();
  }

  void nextMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
    });
    loadData();
  }

  Map<String, dynamic>? getCategoryData(String categoryName) {
    try {
      return categories.firstWhere((cat) => cat['name'] == categoryName);
    } catch (e) {
      return null;
    }
  }

  IconData getIconByName(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'bus':
        return Icons.directions_bus;
      case 'movie':
        return Icons.movie;
      case 'health':
        return Icons.favorite;
      case 'school':
        return Icons.school;
      case 'shopping':
        return Icons.shopping_cart;
      case 'home':
        return Icons.home;
      case 'phone':
        return Icons.phone_android;
      case 'sports':
        return Icons.sports_soccer;
      case 'more':
        return Icons.more_horiz;
      default:
        return Icons.category;
    }
  }

  IconData getCategoryIcon(String categoryName) {
    final categoryData = getCategoryData(categoryName);
    if (categoryData == null) return Icons.category;
    return getIconByName(categoryData['icon']);
  }

  Color getCategoryColor(String categoryName) {
    final categoryData = getCategoryData(categoryName);
    if (categoryData == null) return Colors.grey;
    return Color(categoryData['color']);
  }

  Map<String, double> getCategoryTotals() {
    final Map<String, double> grouped = {};

    for (var expense in expenses) {
      final category = expense['category'];
      final amount = expense['amount'] as double;
      grouped[category] = (grouped[category] ?? 0) + amount;
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final recentExpenses = expenses.take(3).toList();
    final categoryTotals = getCategoryTotals();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: 50,
        backgroundColor: const Color(0xFFFDF7FF),
        elevation: 0,
        title: SizedBox(
          height: 30,
          child: Image.asset(
            'assets/images/logo_kash.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF9F67FF)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: previousMonth,
                        icon: const Icon(Icons.chevron_left),
                        color: Colors.white,
                      ),
                      Expanded(
                        child: Text(
                          monthFormat.format(selectedMonth),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: nextMonth,
                        icon: const Icon(Icons.chevron_right),
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Gasto total',
                              style: TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              moneyFormat.format(total),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${expenses.length} gastos registrados',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 110,
                        height: 110,
                        child: Image.asset(
                          'assets/images/wallet.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Últimos gastos',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

            recentExpenses.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'No hay gastos en este mes',
                      style: TextStyle(color: Colors.black54),
                    ),
                  )
                : Column(
                    children: recentExpenses.map((expense) {
                      final category = expense['category'];
                      final date = DateTime.parse(expense['date']);

                      return _expenseItem(
                        icon: getCategoryIcon(category),
                        title: expense['title'],
                        category: category,
                        date: dateFormat.format(date),
                        amount: moneyFormat.format(expense['amount']),
                        color: getCategoryColor(category),
                      );
                    }).toList(),
                  ),

            const SizedBox(height: 24),

            const Text(
              'Estadística del mes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

            categoryTotals.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'No hay datos para mostrar',
                      style: TextStyle(color: Colors.black54),
                    ),
                  )
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 190,
                          child: PieChart(
                            PieChartData(
                              sections: categoryTotals.entries.map((entry) {
                                final percent = total == 0
                                    ? 0
                                    : (entry.value / total) * 100;

                                return PieChartSectionData(
                                  value: entry.value,
                                  color: getCategoryColor(entry.key),
                                  title: '${percent.toStringAsFixed(0)}%',
                                  radius: 55,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                );
                              }).toList(),
                              centerSpaceRadius: 38,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Column(
                          children: categoryTotals.entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 6,
                                    backgroundColor: getCategoryColor(
                                      entry.key,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      entry.key,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  Text(
                                    moneyFormat.format(entry.value),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

            const SizedBox(height: 1),
          ],
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
        elevation: 8,
        onPressed: () async {
          await Navigator.pushNamed(context, '/add');
          loadData();
        },
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),

      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFFFFF7FF),
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        elevation: 8,
        child: SizedBox(
          height: 72,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(
                icon: Icons.home,
                label: 'Inicio',
                isSelected: true,
                onTap: () {},
              ),
              _navItem(
                icon: Icons.receipt,
                label: 'Gastos',
                isSelected: false,
                onTap: () async {
                  await Navigator.pushNamed(context, '/expenses');
                  loadData();
                },
              ),

              const SizedBox(width: 58),

              _navItem(
                icon: Icons.category,
                label: 'Categorías',
                isSelected: false,
                onTap: () async {
                  await Navigator.pushNamed(context, '/categories');
                  loadData();
                },
              ),
              _navItem(
                icon: Icons.bar_chart,
                label: 'Datos',
                isSelected: false,
                onTap: () async {
                  await Navigator.pushNamed(context, '/stats');
                  loadData();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _navItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = isSelected ? const Color(0xFF7C3AED) : Colors.grey;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 70,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _expenseItem({
    required IconData icon,
    required String title,
    required String category,
    required String date,
    required String amount,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(category, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 2),
                Text(
                  date,
                  style: const TextStyle(color: Colors.black38, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
