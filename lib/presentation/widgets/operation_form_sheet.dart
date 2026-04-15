import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/financial_record.dart';
import '../viewmodels/transaction_view_model.dart';

class OperationFormSheet extends StatefulWidget {
  const OperationFormSheet({super.key});

  @override
  State<OperationFormSheet> createState() => _OperationFormSheetState();
}

class _OperationFormSheetState extends State<OperationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  RecordType _type = RecordType.expense;
  String _category = 'Продукты';
  DateTime _selectedDate = DateTime.now();

  static const _expenseCategories = [
    'Продукты',
    'Транспорт',
    'Развлечения',
    'Коммунальные услуги',
    'Здоровье',
  ];

  static const _incomeCategories = [
    'Зарплата',
    'Фриланс',
    'Подарок',
    'Инвестиции',
  ];

  List<String> get _categories =>
      _type == RecordType.income ? _incomeCategories : _expenseCategories;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + insets),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F2EA),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Новая операция',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              SegmentedButton<RecordType>(
                segments: const [
                  ButtonSegment(
                    value: RecordType.expense,
                    label: Text('Расход'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                  ButtonSegment(
                    value: RecordType.income,
                    label: Text('Доход'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) {
                  setState(() {
                    _type = selection.first;
                    _category = _categories.first;
                  });
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Название операции',
                  hintText: 'Например, Зарплата или Покупка продуктов',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите название операции';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Сумма',
                  hintText: 'Например, 1500',
                ),
                validator: (value) {
                  final amount = double.tryParse(
                    value?.replaceAll(',', '.') ?? '',
                  );
                  if (amount == null || amount <= 0) {
                    return 'Введите корректную сумму';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                items: _categories
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
                decoration: const InputDecoration(labelText: 'Категория'),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(18),
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Дата операции'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat('dd.MM.yyyy').format(_selectedDate)),
                      const Icon(Icons.calendar_today_outlined, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Комментарий',
                  hintText: 'Необязательное описание операции',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  child: const Text('Сохранить операцию'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialDate: _selectedDate,
      locale: const Locale('ru', 'RU'),
      useRootNavigator: true,
    );

    if (selected != null) {
      setState(() => _selectedDate = selected);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final vm = context.read<TransactionViewModel>();

    await vm.addRecord(
      FinancialRecord(
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text.replaceAll(',', '.')),
        type: _type,
        category: _category,
        date: _selectedDate,
        note: _noteController.text.trim(),
      ),
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
    final message = vm.errorMessage ?? 'Операция сохранена';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
