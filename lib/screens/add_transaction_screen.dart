// lib/screens/add_transaction_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _titleCtrl = TextEditingController(); // This is now used correctly
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  bool _isIncome = false;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    final catBox = Hive.box<CategoryModel>('categories');
    if (catBox.isNotEmpty) {
      // Set initial category to the first one available
      _selectedCategoryId = catBox.values.first.id;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category')));
      return;
    }

    final box = Hive.box<TransactionModel>('transactions');
    final id = _uuid.v4();
    final title = _titleCtrl.text.trim(); // Get the title
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;

    final tx = TransactionModel(
      id: id,
      title: title, // Save the title
      categoryId: _selectedCategoryId!,
      amount: amount,
      date: _selectedDate,
      isIncome: _isIncome,
    );

    await box.put(id, tx);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate,
        firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
        lastDate: DateTime.now().add(const Duration(days: 365)));
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountCtrl,
                decoration:
                    const InputDecoration(labelText: 'Amount', prefixText: '₹ '),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter amount';
                  final parsed = double.tryParse(v);
                  if (parsed == null || parsed <= 0) return 'Enter valid amount';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<Box<CategoryModel>>(
                  valueListenable:
                      Hive.box<CategoryModel>('categories').listenable(),
                  builder: (context, box, _) {
                    final categories = box.values.toList();
                    if (categories.isEmpty) {
                      return const Text("Please add a category first!");
                    }
                    if (_selectedCategoryId == null || !categories.any((c) => c.id == _selectedCategoryId)) {
                      _selectedCategoryId = categories.first.id;
                    }
                    return DropdownButtonFormField<String>(
                      value: _selectedCategoryId,
                      items: categories
                          .map((c) => DropdownMenuItem(
                              value: c.id,
                              child: Row(children: [
                                CircleAvatar(
                                    radius: 12,
                                    backgroundColor: c.color.withOpacity(0.15),
                                    child: Icon(c.icon, size: 14, color: c.color)),
                                const SizedBox(width: 8),
                                Text(c.name)
                              ])))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategoryId = v),
                      decoration: const InputDecoration(labelText: 'Category'),
                    );
                  }),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child:
                          Text('Date: ${DateFormat.yMMMd().format(_selectedDate)}')),
                  TextButton(onPressed: _pickDate, child: const Text('Change')),
                ],
              ),
              SwitchListTile(
                title: const Text('Is this an income?'),
                value: _isIncome,
                onChanged: (v) => setState(() => _isIncome = v),
              ),
              const SizedBox(height: 20),
              SizedBox(
                  width: double.infinity,
                  height: 50,
                  child:
                      ElevatedButton(onPressed: _save, child: const Text('Save Transaction'))),
            ]),
          ),
        ),
      ),
    );
  }
}