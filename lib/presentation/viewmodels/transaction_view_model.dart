import 'package:flutter/foundation.dart';

import '../../data/financial_repository.dart';
import '../../models/financial_record.dart';

class TransactionViewModel extends ChangeNotifier {
  TransactionViewModel(this._repository);

  final FinancialRepository _repository;

  final List<FinancialRecord> _records = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<FinancialRecord> get records => List.unmodifiable(_records);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get totalIncome => _sumByType(RecordType.income);
  double get totalExpense => _sumByType(RecordType.expense);
  double get balance => totalIncome - totalExpense;

  Map<String, double> get expenseByCategory {
    final result = <String, double>{};

    for (final record in _records.where(
      (item) => item.type == RecordType.expense,
    )) {
      result.update(
        record.category,
        (value) => value + record.amount,
        ifAbsent: () => record.amount,
      );
    }

    return result;
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final items = await _repository.fetchRecords();
      _records
        ..clear()
        ..addAll(items);
    } catch (_) {
      _records.clear();
      _errorMessage =
          'Не удалось загрузить операции. Проверьте хранилище и попробуйте снова.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRecord(FinancialRecord record) async {
    try {
      _errorMessage = null;
      await _repository.addRecord(record);
      await load();
    } catch (_) {
      _errorMessage = 'Не удалось сохранить операцию. Попробуйте еще раз.';
      notifyListeners();
    }
  }

  double _sumByType(RecordType type) {
    return _records
        .where((record) => record.type == type)
        .fold(0.0, (sum, record) => sum + record.amount);
  }
}
