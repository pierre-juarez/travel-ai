import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpenseTrackingScreen extends ConsumerStatefulWidget {
  const ExpenseTrackingScreen({super.key});

  @override
  ConsumerState<ExpenseTrackingScreen> createState() => _ExpenseTrackingScreenState();
}

class _ExpenseTrackingScreenState extends ConsumerState<ExpenseTrackingScreen> {
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final List _expenses = <dynamic>[];
  final bool _isLoading = true;

  final List<String> _categories = <String>['Transporte', 'Comida', 'Entradas', 'Souvenirs', 'Alojamiento', 'Otros'];

  @override
  void initState() {
    super.initState();
    _categoryController.text = _categories[0];
    _loadExpenses();
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadExpenses() async {}

  Future<void> _addExpense() async {}

  double get _totalSpent => _expenses.fold(0, (double sum, expense) => sum + expense.amount);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Registro de Gastos')),
    body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SafeArea(
            child: Column(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(16.0),
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('Gastado', style: Theme.of(context).textTheme.bodySmall),
                              Text(
                                'S/ ${_totalSpent.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Text('Restante', style: Theme.of(context).textTheme.bodySmall),
                              Text(
                                'S/ ${'remaining.toStringAsFixed(2)'}',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: true ? Colors.red : Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: 0 / 100, minHeight: 8, backgroundColor: Colors.grey[300]),
                      const SizedBox(height: 4),
                      Text('${'percentSpent.toStringAsFixed(1)'}% del presupuesto', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text('Agregar Gasto', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _categoryController.text,
                            decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder()),
                            items: _categories
                                .map((String category) => DropdownMenuItem(value: category, child: Text(category)))
                                .toList(),
                            onChanged: (String? value) {
                              if (value != null) {
                                _categoryController.text = value;
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _amountController,
                            decoration: const InputDecoration(
                              labelText: 'Monto (S/)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _descriptionController,
                            decoration: const InputDecoration(labelText: 'Descripción (opcional)', border: OutlineInputBorder()),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _addExpense,
                            icon: const Icon(Icons.add),
                            label: const Text('Agregar Gasto'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _expenses.isEmpty
                      ? const Center(child: Text('No hay gastos registrados'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: _expenses.length,
                          itemBuilder: (BuildContext context, int index) {
                            final expense = _expenses[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(child: Icon(_getCategoryIcon(expense.category))),
                                title: Text(expense.category),
                                subtitle: expense.description != null
                                    ? Text(expense.description!)
                                    : Text('${expense.date.day}/${expense.date.month}/${expense.date.year}'),
                                trailing: Text(
                                  'S/ ${expense.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
  );

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Transporte':
        return Icons.directions_car;
      case 'Comida':
        return Icons.restaurant;
      case 'Entradas':
        return Icons.confirmation_number;
      case 'Souvenirs':
        return Icons.shopping_bag;
      case 'Alojamiento':
        return Icons.hotel;
      default:
        return Icons.attach_money;
    }
  }
}
