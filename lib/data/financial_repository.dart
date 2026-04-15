import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/financial_record.dart';
import 'app_database.dart';

class FinancialRepository {
  FinancialRepository(this._database);

  final AppDatabase _database;
  static const _webStorageKey = 'finance_flow_records';

  Future<List<FinancialRecord>> fetchRecords() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final storedItems = prefs.getStringList(_webStorageKey) ?? const [];

      final records = storedItems
          .map((item) => jsonDecode(item) as Map<String, dynamic>)
          .map((map) => FinancialRecord.fromMap(map))
          .toList();

      records.sort(_compareRecords);
      return records;
    }

    final db = await _database.database();
    final maps = await db.query(
      AppDatabase.recordsTable,
      orderBy: 'date DESC, id DESC',
    );

    return maps
        .map(
          (map) => FinancialRecord.fromMap({
            ...map,
            'amount': (map['amount'] as num).toDouble(),
          }),
        )
        .toList();
  }

  Future<void> addRecord(FinancialRecord record) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final storedItems = prefs.getStringList(_webStorageKey) ?? <String>[];
      final webRecord = FinancialRecord(
        id: record.id ?? DateTime.now().microsecondsSinceEpoch,
        title: record.title,
        amount: record.amount,
        type: record.type,
        category: record.category,
        date: record.date,
        note: record.note,
      );

      storedItems.add(jsonEncode(webRecord.toMap()));
      await prefs.setStringList(_webStorageKey, storedItems);
      return;
    }

    final db = await _database.database();
    await db.insert(
      AppDatabase.recordsTable,
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  int _compareRecords(FinancialRecord a, FinancialRecord b) {
    final dateCompare = b.date.compareTo(a.date);
    if (dateCompare != 0) {
      return dateCompare;
    }

    return (b.id ?? 0).compareTo(a.id ?? 0);
  }
}
