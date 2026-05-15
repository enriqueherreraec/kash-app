import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  String? category;
  DateTime? selectedDate;
  Map<String, dynamic>? expenseToEdit;
  bool loadedData = false;

  List<Map<String, dynamic>> categoriesList = [];

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    final data = await DBHelper.getCategories();

    setState(() {
      categoriesList = data;

      if (category == null && categoriesList.isNotEmpty) {
        category = categoriesList.first['name'];
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!loadedData) {
      final args = ModalRoute.of(context)?.settings.arguments;

      if (args != null && args is Map<String, dynamic>) {
        expenseToEdit = args;
        amountController.text = args['amount'].toString();
        descController.text = args['title'];
        category = args['category'];

        selectedDate = DateTime.parse(args['date']);
        dateController.text = DateFormat('dd/MM/yyyy').format(selectedDate!);
      }

      loadedData = true;
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
        dateController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
      });
    }
  }

  Future<void> selectCategory() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 15),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 390, maxHeight: 470),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(18, 18, 18, 12),
                  child: Row(
                    children: [
                      Text(
                        'Selecciona una categoría',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(top: 10, bottom: 24),
                    itemCount: categoriesList.length,
                    itemBuilder: (context, index) {
                      final item = categoriesList[index];
                      final name = item['name'].toString();
                      final isSelected = name == category;

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 3,
                        ),
                        title: Text(
                          name,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF7C3AED)
                                : Colors.black87,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle,
                                color: Color(0xFF7C3AED),
                              )
                            : null,
                        onTap: () {
                          Navigator.pop(context, name);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        category = selected;
      });
    }
  }

  Future<void> saveExpense() async {
    if (amountController.text.trim().isEmpty) {
      showMessage('Debes ingresar un monto');
      return;
    }

    final amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      showMessage('Debes ingresar un monto válido');
      return;
    }

    if (category == null || category!.trim().isEmpty) {
      showMessage('Debes seleccionar una categoría');
      return;
    }

    if (selectedDate == null || dateController.text.trim().isEmpty) {
      showMessage('Debes seleccionar una fecha');
      return;
    }

    if (descController.text.trim().isEmpty) {
      showMessage('Debes ingresar una descripción');
      return;
    }

    final expenseData = {
      'title': descController.text.trim(),
      'amount': amount,
      'category': category,
      'date': selectedDate!.toIso8601String(),
    };

    if (expenseToEdit == null) {
      await DBHelper.insertExpense(expenseData);
    } else {
      await DBHelper.updateExpense(expenseToEdit!['id'], expenseData);
    }

    Navigator.pop(context, true);
  }

  InputDecoration _inputStyle(String label, {Widget? icon}) {
    return InputDecoration(
      labelText: label,
      suffixIcon: icon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: Colors.grey.withOpacity(0.18),
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = expenseToEdit != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        title: Text(isEditing ? 'Editar gasto' : 'Nuevo gasto'),
        backgroundColor: const Color(0xFFFDF7FF),
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 45,
              backgroundColor: const Color(0xFFE9D5FF),
              child: Icon(
                isEditing ? Icons.edit : Icons.account_balance_wallet,
                size: 45,
                color: Colors.deepPurple.shade600,
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: _inputStyle('Monto').copyWith(prefixText: '\$ '),
            ),

            const SizedBox(height: 18),

            GestureDetector(
              onTap: selectCategory,
              child: AbsorbPointer(
                child: TextField(
                  controller: TextEditingController(text: category ?? ''),
                  decoration: _inputStyle(
                    'Categoría',
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: dateController,
              readOnly: true,
              onTap: selectDate,
              decoration: _inputStyle(
                'Fecha',
                icon: const Icon(
                  Icons.calendar_month,
                  color: Color(0xFF7C3AED),
                ),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: descController,
              maxLines: 4,
              decoration: _inputStyle('Descripción'),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: saveExpense,
                child: Text(
                  isEditing ? 'Actualizar gasto' : 'Guardar gasto',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
