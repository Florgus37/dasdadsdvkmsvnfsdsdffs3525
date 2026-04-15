enum RecordType { income, expense }

class FinancialRecord {
  const FinancialRecord({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
  });

  final int? id;
  final String title;
  final double amount;
  final RecordType type;
  final String category;
  final DateTime date;
  final String note;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory FinancialRecord.fromMap(Map<String, Object?> map) {
    return FinancialRecord(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: map['amount'] as double,
      type: RecordType.values.byName(map['type'] as String),
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String? ?? '',
    );
  }
}
