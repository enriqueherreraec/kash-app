import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Map<String, dynamic>> categories = [];

  final moneyFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  final List<Map<String, dynamic>> availableIcons = [
    {'name': 'restaurant', 'icon': Icons.restaurant},
    {'name': 'bus', 'icon': Icons.directions_bus},
    {'name': 'movie', 'icon': Icons.movie},
    {'name': 'health', 'icon': Icons.favorite},
    {'name': 'school', 'icon': Icons.school},
    {'name': 'shopping', 'icon': Icons.shopping_cart},
    {'name': 'home', 'icon': Icons.home},
    {'name': 'phone', 'icon': Icons.phone_android},
    {'name': 'sports', 'icon': Icons.sports_soccer},
    {'name': 'more', 'icon': Icons.more_horiz},
  ];

  final List<Color> availableColors = [
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.redAccent,
    Colors.orange,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.brown,
    Colors.grey,
  ];

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    final data = await DBHelper.getCategoryStats();
    setState(() {
      categories = data;
    });
  }

  IconData getIcon(String iconName) {
    final match = availableIcons.firstWhere(
      (item) => item['name'] == iconName,
      orElse: () => {'name': 'more', 'icon': Icons.category},
    );

    return match['icon'];
  }

  Future<void> showCategoryDialog({Map<String, dynamic>? category}) async {
    final isEditing = category != null;
    final oldName = isEditing ? category['name'].toString() : '';

    final nameController = TextEditingController(
      text: isEditing ? category['name'] : '',
    );

    String selectedIcon = isEditing ? category['icon'] : 'restaurant';
    Color selectedColor = isEditing ? Color(category['color']) : Colors.green;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                isEditing ? 'Editar categoría' : 'Nueva categoría',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre de categoría',
                        filled: true,
                        fillColor: const Color(0xFFF7F3FF),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFF7C3AED),
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Elige un icono',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: availableIcons.map((item) {
                        final isSelected = selectedIcon == item['name'];

                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedIcon = item['name'];
                            });
                          },
                          child: CircleAvatar(
                            backgroundColor: isSelected
                                ? const Color(0xFF7C3AED).withOpacity(0.18)
                                : const Color(0xFFF1EEF7),
                            child: Icon(
                              item['icon'],
                              color: isSelected
                                  ? const Color(0xFF7C3AED)
                                  : Colors.grey,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Elige un color',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: availableColors.map((color) {
                        final isSelected = selectedColor.value == color.value;

                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedColor = color;
                            });
                          },
                          child: CircleAvatar(
                            backgroundColor: color,
                            child: isSelected
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () async {
                    final newName = nameController.text.trim();

                    if (newName.isEmpty) return;

                    final data = {
                      'name': newName,
                      'icon': selectedIcon,
                      'color': selectedColor.value,
                    };

                    if (isEditing) {
                      await DBHelper.updateCategory(category['id'], data);

                      if (oldName != newName) {
                        await DBHelper.updateCategoryNameInExpenses(
                          oldName,
                          newName,
                        );
                      }
                    } else {
                      await DBHelper.insertCategory(data);
                    }

                    Navigator.pop(context);
                    loadCategories();
                  },
                  child: Text(isEditing ? 'Actualizar' : 'Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> confirmDeleteCategory(Map<String, dynamic> category) async {
    final count = category['count'] ?? 0;

    if (count > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'No puedes eliminar una categoría que tiene gastos registrados',
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Eliminar categoría'),
          content: Text('¿Seguro que quieres eliminar "${category['name']}"?'),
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
      await DBHelper.deleteCategory(category['id']);
      loadCategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        title: const Text('Categorías'),
        backgroundColor: const Color(0xFFFDF7FF),
        elevation: 0,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            onPressed: () {
              showCategoryDialog();
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: categories.isEmpty
            ? const Center(child: Text('No hay categorías registradas'))
            : ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final color = Color(category['color']);

                  return _categoryItem(
                    icon: getIcon(category['icon']),
                    title: category['name'],
                    subtitle: '${category['count']} gastos',
                    amount: moneyFormat.format(category['total']),
                    color: color,
                    onEdit: () {
                      showCategoryDialog(category: category);
                    },
                    onDelete: () {
                      confirmDeleteCategory(category);
                    },
                  );
                },
              ),
      ),
    );
  }

  static Widget _categoryItem({
    required IconData icon,
    required String title,
    required String subtitle,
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
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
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
                    tooltip: 'Editar categoría',
                    icon: const Icon(Icons.edit, size: 20),
                    color: Colors.blue,
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: 'Eliminar categoría',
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
