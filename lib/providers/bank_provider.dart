import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/wallet_model.dart';
import '../models/transaction_model.dart';

class PaySource {
  final String name;
  final double amount;
  PaySource({required this.name, required this.amount});
}

class SmartPayResult {
  final bool success;
  final List<PaySource> sources;
  SmartPayResult({required this.success, required this.sources});
}

class BankProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  double _mainBalance = 0;
  List<WalletModel> _wallets = [];
  List<TransactionModel> _transactions = [];
  bool _isLoaded = false;

  double get mainBalance => _mainBalance;
  List<WalletModel> get wallets => List.unmodifiable(_wallets);
  List<TransactionModel> get transactions {
    final list = List<TransactionModel>.from(_transactions);
    list.sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(list);
  }
  bool get isLoaded => _isLoaded;

  String? get _uid => _auth.currentUser?.uid;

  Future<void> load() async {
    if (_uid == null) return;

    // Загружаем данные пользователя
    final userDoc = await _db.collection('users').doc(_uid).get();
    if (userDoc.exists) {
      _mainBalance = (userDoc.data()?['balance'] as num?)?.toDouble() ?? 0;
    }

    // Загружаем кошельки
    final walletsSnap = await _db
        .collection('users')
        .doc(_uid)
        .collection('wallets')
        .get();

    if (walletsSnap.docs.isEmpty) {
      // Создаём дефолтные кошельки
      for (final w in defaultWallets()) {
        await _db
            .collection('users')
            .doc(_uid)
            .collection('wallets')
            .doc(w.id)
            .set(w.toMap());
      }
      _wallets = defaultWallets();
    } else {
      _wallets = walletsSnap.docs
          .map((d) => WalletModel.fromMap(d.data()))
          .toList();
    }

    // Загружаем транзакции
    final txSnap = await _db
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .orderBy('date', descending: true)
        .limit(50)
        .get();

    _transactions = txSnap.docs
        .map((d) => TransactionModel.fromMap(d.data()))
        .toList();

   _isLoaded = true;
  listenTransactions();
  notifyListeners();
  }

  void listenTransactions() {
  if (_uid == null) return;
  _db
      .collection('users')
      .doc(_uid)
      .collection('transactions')
      .orderBy('date', descending: true)
      .limit(50)
      .snapshots()
      .listen((snap) {
    _transactions = snap.docs
        .map((d) => TransactionModel.fromMap(d.data()))
        .toList();
    notifyListeners();
  });
}

void reset() {
  _mainBalance = 0;
  _wallets = [];
  _transactions = [];
  _isLoaded = false;
  notifyListeners();
}

  Future<void> topUp(double amount, String label) async {
    if (_uid == null) return;
    _mainBalance += amount;
    await _db.collection('users').doc(_uid).update({
      'balance': _mainBalance,
    });
    await _addTransaction(TransactionType.income, amount, label, null);
    notifyListeners();
  }

  Future<bool> transferToWallet(String walletId, double amount) async {
    if (_uid == null) return false;
    if (_mainBalance < amount) return false;

    final wallet = _wallets.firstWhere((w) => w.id == walletId);
    _mainBalance -= amount;
    wallet.balance += amount;

    await _db.collection('users').doc(_uid).update({
      'balance': _mainBalance,
    });
    await _db
        .collection('users')
        .doc(_uid)
        .collection('wallets')
        .doc(walletId)
        .update({'balance': wallet.balance});

    await _addTransaction(
        TransactionType.transfer, amount, 'Перевод → ${wallet.name}', walletId);
    notifyListeners();
    return true;
  }

void updateBalance(double newBalance) {
  if (_mainBalance != newBalance) {
    _mainBalance = newBalance;
    notifyListeners();
  }
}

Future<void> reload() async {
  _isLoaded = false;
  await load();
}

  Future<bool> payFromWallet(
      String walletId, double amount, String label) async {
    if (_uid == null) return false;
    final wallet = _wallets.firstWhere((w) => w.id == walletId);
    if (wallet.balance < amount) return false;

    wallet.balance -= amount;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('wallets')
        .doc(walletId)
        .update({'balance': wallet.balance});

    await _addTransaction(TransactionType.expense, amount, label, walletId);
    notifyListeners();
    return true;
  }

  /// Результат умной оплаты: успех, и откуда что списано (для информирования пользователя).
  Future<SmartPayResult> smartPay({
    required String? primaryWalletId, // null = основной счёт как основной источник
    required double amount,
    required String label,
  }) async {
    if (_uid == null) {
      return SmartPayResult(success: false, sources: []);
    }

    // Проверяем общую доступность средств по всем источникам
    final totalAvailable = _mainBalance +
        _wallets.fold<double>(0, (sum, w) => sum + w.balance);
    if (totalAvailable < amount) {
      return SmartPayResult(success: false, sources: []);
    }

    double remaining = amount;
    final List<PaySource> sources = [];

    // Шаг 1: списываем с основного источника (кошелёк или основной счёт)
    if (primaryWalletId != null) {
      final wallet = _wallets.firstWhere((w) => w.id == primaryWalletId);
      final fromWallet = remaining < wallet.balance ? remaining : wallet.balance;
      if (fromWallet > 0) {
        wallet.balance -= fromWallet;
        await _db
            .collection('users')
            .doc(_uid)
            .collection('wallets')
            .doc(wallet.id)
            .update({'balance': wallet.balance});
        sources.add(PaySource(name: wallet.name, amount: fromWallet));
        remaining -= fromWallet;
      }
    } else {
      final fromMain = remaining < _mainBalance ? remaining : _mainBalance;
      if (fromMain > 0) {
        _mainBalance -= fromMain;
        await _db.collection('users').doc(_uid).update({
          'balance': _mainBalance,
        });
        sources.add(PaySource(name: 'Основной счёт', amount: fromMain));
        remaining -= fromMain;
      }
    }

    // Шаг 2: если не хватило и основным источником был кошелёк — добираем с основного счёта
    if (remaining > 0.001 && primaryWalletId != null) {
      final fromMain = remaining < _mainBalance ? remaining : _mainBalance;
      if (fromMain > 0) {
        _mainBalance -= fromMain;
        await _db.collection('users').doc(_uid).update({
          'balance': _mainBalance,
        });
        sources.add(PaySource(name: 'Основной счёт', amount: fromMain));
        remaining -= fromMain;
      }
    }

    // Шаг 3: если всё ещё не хватает — добираем по очереди с других кошельков
    if (remaining > 0.001) {
      for (final wallet in _wallets) {
        if (wallet.id == primaryWalletId) continue; // уже использован
        if (remaining <= 0.001) break;
        final fromWallet = remaining < wallet.balance ? remaining : wallet.balance;
        if (fromWallet > 0) {
          wallet.balance -= fromWallet;
          await _db
              .collection('users')
              .doc(_uid)
              .collection('wallets')
              .doc(wallet.id)
              .update({'balance': wallet.balance});
          sources.add(PaySource(name: wallet.name, amount: fromWallet));
          remaining -= fromWallet;
        }
      }
    }

    // Записываем единую транзакцию на полную сумму (источники — в описании при необходимости)
    await _addTransaction(TransactionType.expense, amount, label, primaryWalletId);
    notifyListeners();

    return SmartPayResult(success: remaining <= 0.001, sources: sources);
  }

  Future<bool> payFromMain(double amount, String label) async {
    if (_uid == null) return false;
    if (_mainBalance < amount) return false;

    _mainBalance -= amount;
    await _db.collection('users').doc(_uid).update({
      'balance': _mainBalance,
    });

    await _addTransaction(TransactionType.expense, amount, label, null);
    notifyListeners();
    return true;
  }

  Future<void> addWallet(String name, String emoji, String colorHex) async {
    if (_uid == null) return;
    final wallet = WalletModel(
      id: const Uuid().v4(),
      name: name,
      balance: 0,
      emoji: emoji,
      colorHex: colorHex,
    );
    _wallets.add(wallet);
    await _db
        .collection('users')
        .doc(_uid)
        .collection('wallets')
        .doc(wallet.id)
        .set(wallet.toMap());
    notifyListeners();
  }
  

 Future<void> _addTransaction(TransactionType type, double amount,
    String label, String? walletId) async {
  if (_uid == null) return;
  final tx = TransactionModel(
    id: const Uuid().v4(),
    type: type,
    amount: amount,
    label: label,
    walletId: walletId,
    date: DateTime.now(),
  );
  _transactions.insert(0, tx);
  notifyListeners();

  await _db
      .collection('users')
      .doc(_uid)
      .collection('transactions')
      .doc(tx.id)
      .set(tx.toMap());

  await _db.collection('transactions').doc(tx.id).set({
    ...tx.toMap(),
    'userId': _uid,
    'userEmail': _auth.currentUser?.email,
  });
}
}