import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'package:intl/intl.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Map<String, dynamic>> expenses = [];
  List<Map<String, dynamic>> filteredExpenses = [];
  List<Map<String, dynamic>> categories = [];

  DateTime selectedMonth = DateTime.now();
  String searchQuery = '';

  final moneyFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  final monthFormat = DateFormat('MMMM yyyy', 'es_ES');
  final dateHeaderFormat = DateFormat('EEEE, d MMMM', 'es_ES');

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final expensesData = await DBHelper.getExpenses();
    final categoriesData = await DBHelper.getCategories();

    final monthlyExpenses = expensesData.where((expense) {
      final date = DateTime.parse(expense['date']);
      return date.month == selectedMonth.month &&
          date.year == selectedMonth.year;
    }).toList();

    monthlyExpenses.sort((a, b) {
      final dateA = DateTime.parse(a['date']);
      final dateB = DateTime.parse(b['date']);
      return dateB.compareTo(dateA);
    });

    setState(() {
      expenses = monthlyExpenses;
      categories = categoriesData;
    });

    applySearch(searchQuery);
  }

  void applySearch(String query) {
    final cleanQuery = query.toLowerCase().trim();

    final results = expenses.where((expense) {
      final title = expense['title'].toString().toLowerCase();
      final category = expense['category'].toString().toLowerCase();
      final amount = expense['amount'].toString().toLowerCase();

      return title.contains(cleanQuery) ||
          category.contains(cleanQuery) ||
          amount.contains(cleanQuery);
    }).toList();

    results.sort((a, b) {
      final dateA = DateTime.parse(a['date']);
      final dateB = DateTime.parse(b['date']);
      return dateB.compareTo(dateA);
    });

    setState(() {
      searchQuery = query;
      filteredExpenses = results;
    });
  }

  void previousMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
      searchQuery = '';
    });
    loadData();
  }

  void nextMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
      searchQuery = '';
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

    if (categoryData == null) {
      return Icons.category;
    }

    return getIconByName(categoryData['icon']);
  }

  Color getCategoryColor(String categoryName) {
    final categoryData = getCategoryData(categoryName);

    if (categoryData == null) {
      return Colors.grey;
    }

    return Color(categoryData['color']);
  }

  Future<void> editExpense(Map<String, dynamic> expense) async {
    final result = await Navigator.pushNamed(
      context,
      '/add',
      arguments: expense,
    );

    if (result == true) {
      loadData();
    }
  }

  Future<void> confirmDeleteExpense(Map<String, dynamic> expense) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar gasto'),
          content: Text('¿Seguro que quieres eliminar "${expense['title']}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await DBHelper.deleteExpense(expense['id']);
      loadData();
    }
  }

  Map<String, List<Map<String, dynamic>>> groupByDate() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (var expense in filteredExpenses) {
      final date = DateTime.parse(expense['date']);
      final formatted = dateHeaderFormat.format(date);

      if (!grouped.containsKey(formatted)) {
        grouped[formatted] = [];
      }

      grouped[formatted]!.add(expense);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final groupedExpenses = groupByDate();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        title: const Text('Mis gastos'),
        backgroundColor: const Color(0xFFFDF7FF),
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            TextField(
              onChanged: applySearch,
              decoration: InputDecoration(
                hintText: 'Buscar gasto...',
                suffixIcon: searchQuery.isEmpty
                    ? const Icon(Icons.search)
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          applySearch('');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,

                // 🔥 AQUÍ ESTÁ LA CORRECCIÓN
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: previousMonth,
                    icon: const Icon(Icons.chevron_left),
                    color: const Color(0xFF7C3AED),
                  ),
                  Expanded(
                    child: Text(
                      monthFormat.format(selectedMonth),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: nextMonth,
                    icon: const Icon(Icons.chevron_right),
                    color: const Color(0xFF7C3AED),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Expanded(
              child: filteredExpenses.isEmpty
                  ? Center(
                      child: Text(
                        searchQuery.isEmpty
                            ? 'No hay gastos registrados en este mes'
                            : 'No se encontraron gastos',
                        style: const TextStyle(color: Colors.black54),
                      ),
                    )
                  : ListView(
                      children: groupedExpenses.entries.map((entry) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 8,
                                bottom: 10,
                              ),
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            ...entry.value.map((expense) {
                              final category = expense['category'];

                              return _expenseItem(
                                icon: getCategoryIcon(category),
                                title: expense['title'],
                                category: category,
                                amount: moneyFormat.format(expense['amount']),
                                color: getCategoryColor(category),
                                onEdit: () {
                                  editExpense(expense);
                                },
                                onDelete: () {
                                  confirmDeleteExpense(expense);
                                },
                              );
                            }),
                          ],
                        );
                      }).toList(),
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
    required String amount,
    required Color color,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Editar gasto',
                    icon: const Icon(Icons.edit, size: 20),
                    color: Colors.blue,
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: 'Eliminar gasto',
                    icon: const Icon(Icons.delete, size: 20),
                    color: Colors.redAccent,
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
