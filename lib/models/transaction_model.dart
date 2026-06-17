import 'dart:convert';

enum TransactionType { income, expense, transfer }

class TransactionModel {
  final String id;
  final TransactionType type;
  final double amount;
  final String label;
  final String? walletId;
  final DateTime date;

  const TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.label,
    this.walletId,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type.name,
    'amount': amount,
    'label': label,
    'walletId': walletId,
    'date': date.toIso8601String(),
  };

  factory TransactionModel.fromMap(Map<String, dynamic> m) => TransactionModel(
    id: m['id'],
    type: TransactionType.values.byName(m['type']),
    amount: (m['amount'] as num).toDouble(),
    label: m['label'],
    walletId: m['walletId'],
    date: DateTime.parse(m['date']),
  );

  String toJson() => jsonEncode(toMap());
  factory TransactionModel.fromJson(String s) =>
      TransactionModel.fromMap(jsonDecode(s));
}