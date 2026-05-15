import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  List<Map<String, dynamic>> expenses = [];
  List<Map<String, dynamic>> categories = [];
  double total = 0;
  Map<String, double> categoryTotals = {};
  Map<int, double> monthlyTotals = {};

  DateTime selectedMonth = DateTime.now();
  DateTime? startDate;
  DateTime? endDate;

  int selectedChart = 0; // 0 = circular, 1 = anual por meses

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
    loadStats();
  }

  Future<void> loadStats() async {
    final allExpenses = await DBHelper.getExpenses();
    final allCategories = await DBHelper.getCategories();

    final filteredExpenses = allExpenses.where((expense) {
      final expenseDate = DateTime.parse(expense['date']);

      if (startDate == null && endDate == null) {
        return expenseDate.month == selectedMonth.month &&
            expenseDate.year == selectedMonth.year;
      }

      if (startDate != null && expenseDate.isBefore(startDate!)) {
        return false;
      }

      if (endDate != null) {
        final finalEndDate = DateTime(
          endDate!.year,
          endDate!.month,
          endDate!.day,
          23,
          59,
          59,
        );

        if (expenseDate.isAfter(finalEndDate)) {
          return false;
        }
      }

      return true;
    }).toList();

    double sum = 0;
    Map<String, double> grouped = {};
    Map<int, double> groupedByMonth = {
      1: 0,
      2: 0,
      3: 0,
      4: 0,
      5: 0,
      6: 0,
      7: 0,
      8: 0,
      9: 0,
      10: 0,
      11: 0,
      12: 0,
    };

    for (var expense in filteredExpenses) {
      final category = expense['category'] ?? 'Otros';
      final amount = expense['amount'] as double;

      sum += amount;
      grouped[category] = (grouped[category] ?? 0) + amount;
    }

    for (var expense in allExpenses) {
      final expenseDate = DateTime.parse(expense['date']);
      final amount = expense['amount'] as double;

      if (expenseDate.year == selectedMonth.year) {
        groupedByMonth[expenseDate.month] =
            (groupedByMonth[expenseDate.month] ?? 0) + amount;
      }
    }

    setState(() {
      expenses = filteredExpenses;
      categories = allCategories;
      total = sum;
      categoryTotals = grouped;
      monthlyTotals = groupedByMonth;
    });
  }

  void previousMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
      startDate = null;
      endDate = null;
    });
    loadStats();
  }

  void nextMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
      startDate = null;
      endDate = null;
    });
    loadStats();
  }

  Color getCategoryColor(String categoryName) {
    try {
      final category = categories.firstWhere(
        (cat) => cat['name'] == categoryName,
      );

      return Color(category['color']);
    } catch (e) {
      return Colors.grey;
    }
  }

  Future<void> selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate ?? selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        startDate = picked;
      });
      loadStats();
    }
  }

  Future<void> selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate ?? selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        endDate = picked;
      });
      loadStats();
    }
  }

  void clearFilters() {
    setState(() {
      startDate = null;
      endDate = null;
    });
    loadStats();
  }

  double getMaxMonthlyTotal() {
    if (monthlyTotals.isEmpty) return 100;

    final maxValue = monthlyTotals.values.reduce((a, b) => a > b ? a : b);

    if (maxValue <= 0) return 100;

    return maxValue + (maxValue * 0.25);
  }

  String getMonthName(int month) {
    const months = [
      '',
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];

    return months[month];
  }

  void showMonthDetail(int month, double amount) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            getMonthName(month),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Gasto total: ${moneyFormat.format(amount)}',
            style: const TextStyle(fontSize: 18, color: Color(0xFF7C3AED)),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasData = expenses.isNotEmpty;
    final isFiltering = startDate != null || endDate != null;

    final spots = monthlyTotals.entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        title: const Text('Estadísticas'),
        backgroundColor: const Color(0xFFFDF7FF),
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isFiltering ? 'Resumen filtrado' : 'Resumen mensual',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

            if (!isFiltering)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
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

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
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
                  Text(
                    isFiltering ? 'Total filtrado' : 'Total del mes',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    moneyFormat.format(total),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${expenses.length} gastos registrados',
                    style: const TextStyle(color: Colors.green),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Filtrar por fechas',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: selectStartDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            color: Color(0xFF7C3AED),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            startDate == null
                                ? 'Desde'
                                : dateFormat.format(startDate!),
                            style: const TextStyle(
                              color: Color(0xFF7C3AED),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: selectEndDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            color: Color(0xFF7C3AED),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            endDate == null
                                ? 'Hasta'
                                : dateFormat.format(endDate!),
                            style: const TextStyle(
                              color: Color(0xFF7C3AED),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (isFiltering)
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: clearFilters,
                  icon: const Icon(Icons.clear),
                  label: const Text('Limpiar filtro'),
                ),
              ),

            const SizedBox(height: 24),

            const Text(
              'Visualización de gastos',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedChart = 0;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: selectedChart == 0
                              ? const Color(0xFF7C3AED)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.pie_chart_outline,
                          color: selectedChart == 0
                              ? Colors.white
                              : const Color(0xFF7C3AED),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedChart = 1;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: selectedChart == 1
                              ? const Color(0xFF7C3AED)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.show_chart,
                          color: selectedChart == 1
                              ? Colors.white
                              : const Color(0xFF7C3AED),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Text(
              selectedChart == 0 ? 'Gastos mensuales' : 'Gastos anuales',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            selectedChart == 0
                ? hasData
                      ? SizedBox(
                          height: 250,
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
                                  radius: 60,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              }).toList(),
                              centerSpaceRadius: 55,
                            ),
                          ),
                        )
                      : const Center(
                          child: Text(
                            'No hay datos para mostrar gráficos',
                            style: TextStyle(color: Colors.black54),
                          ),
                        )
                : Container(
                    width: double.infinity,
                    height: 290,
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
                    child: LineChart(
                      LineChartData(
                        minX: 1,
                        maxX: 12,
                        minY: 0,
                        maxY: getMaxMonthlyTotal(),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Colors.grey.withOpacity(0.18),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 42,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '\$${value.toInt()}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.black54,
                                  ),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final month = value.toInt();

                                if (month < 1 || month > 12) {
                                  return const SizedBox.shrink();
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    '$month',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.black54,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineTouchData: LineTouchData(
                          enabled: true,
                          touchCallback: (event, response) {
                            if (event is FlTapUpEvent &&
                                response != null &&
                                response.lineBarSpots != null &&
                                response.lineBarSpots!.isNotEmpty) {
                              final spot = response.lineBarSpots!.first;
                              final month = spot.x.toInt();
                              final amount = monthlyTotals[month] ?? 0;

                              showMonthDetail(month, amount);
                            }
                          },
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: const Color(0xFF7C3AED),
                            barWidth: 4,
                            isStrokeCapRound: true,
                            belowBarData: BarAreaData(
                              show: true,
                              color: const Color(0xFF7C3AED).withOpacity(0.12),
                            ),
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                final isSelected =
                                    spot.x.toInt() == selectedMonth.month;

                                return FlDotCirclePainter(
                                  radius: isSelected ? 6 : 4,
                                  color: isSelected
                                      ? const Color(0xFF7C3AED)
                                      : const Color(0xFF9F67FF),
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

            const SizedBox(height: 24),

            const Text(
              'Gasto por categoría',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

            hasData
                ? Column(
                    children: categoryTotals.entries.map((entry) {
                      final percent = total == 0 ? 0.0 : entry.value / total;

                      return _categoryBar(
                        title: entry.key,
                        amount: moneyFormat.format(entry.value),
                        percent: percent,
                        color: getCategoryColor(entry.key),
                      );
                    }).toList(),
                  )
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'Todavía no hay gastos registrados en este periodo',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),

            const SizedBox(height: 24),

            if (hasData)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFF9F67FF)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alerta de gasto',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Revisa tus categorías con mayor consumo para controlar mejor tus gastos.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Widget _categoryBar({
    required String title,
    required String amount,
    required double percent,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(amount, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: percent,
            minHeight: 9,
            borderRadius: BorderRadius.circular(20),
            backgroundColor: color.withOpacity(0.12),
            color: color,
          ),
        ],
      ),
    );
  }
}
