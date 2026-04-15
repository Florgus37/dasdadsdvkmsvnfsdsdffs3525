import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/financial_repository.dart';
import 'presentation/viewmodels/transaction_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  final repository = FinancialRepository(database);

  runApp(
    ChangeNotifierProvider(
      create: (_) => TransactionViewModel(repository)..load(),
      child: const FinanceTrackerApp(),
    ),
  );
}
