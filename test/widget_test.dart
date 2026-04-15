import 'package:finance_tracker_practice/data/app_database.dart';
import 'package:finance_tracker_practice/data/financial_repository.dart';
import 'package:finance_tracker_practice/models/financial_record.dart';
import 'package:finance_tracker_practice/presentation/screens/dashboard_screen.dart';
import 'package:finance_tracker_practice/presentation/viewmodels/transaction_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

class _FakeDatabase extends AppDatabase {
  @override
  Future<Database> database() {
    throw UnimplementedError();
  }
}

class _ThrowingRepository extends FinancialRepository {
  _ThrowingRepository() : super(_FakeDatabase());

  @override
  Future<List<FinancialRecord>> fetchRecords() async {
    throw Exception('Storage error');
  }
}

void main() {
  testWidgets('Dashboard shows empty state without records', (tester) async {
    final viewModel = TransactionViewModel(
      FinancialRepository(_FakeDatabase()),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: Scaffold(body: DashboardScreen())),
      ),
    );

    expect(find.text('Finance Flow'), findsOneWidget);
    expect(
      find.text('Операций пока нет. Добавьте первый доход или расход.'),
      findsOneWidget,
    );
  });

  testWidgets('Dashboard does not keep spinner forever on load error', (
    tester,
  ) async {
    final viewModel = TransactionViewModel(_ThrowingRepository());

    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: Scaffold(body: DashboardScreen())),
      ),
    );

    await viewModel.load();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.text(
        'Не удалось загрузить операции. Проверьте хранилище и попробуйте снова.',
      ),
      findsOneWidget,
    );
  });
}
