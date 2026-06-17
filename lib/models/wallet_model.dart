import 'dart:convert';

class WalletModel {
  final String id;
  String name;
  double balance;
  String emoji;
  String colorHex;

  WalletModel({
    required this.id,
    required this.name,
    required this.balance,
    required this.emoji,
    required this.colorHex,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'balance': balance,
    'emoji': emoji,
    'colorHex': colorHex,
  };

  factory WalletModel.fromMap(Map<String, dynamic> m) => WalletModel(
    id: m['id'],
    name: m['name'],
    balance: (m['balance'] as num).toDouble(),
    emoji: m['emoji'],
    colorHex: m['colorHex'],
  );

  String toJson() => jsonEncode(toMap());
  factory WalletModel.fromJson(String s) =>
      WalletModel.fromMap(jsonDecode(s));
}

// Дефолтные кошельки
List<WalletModel> defaultWallets() => [
  WalletModel(
    id: 'food',
    name: 'Еда',
    balance: 0,
    emoji: '🍜',
    colorHex: '#E891B0',
  ),
  WalletModel(
    id: 'clothes',
    name: 'Одежда',
    balance: 0,
    emoji: '👗',
    colorHex: '#B39DDB',
  ),
  WalletModel(
    id: 'fun',
    name: 'Развлечения',
    balance: 0,
    emoji: '🎮',
    colorHex: '#81DDFC',
  ),
];