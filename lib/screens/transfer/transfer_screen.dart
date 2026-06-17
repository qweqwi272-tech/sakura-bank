import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../providers/bank_provider.dart';
import '../../theme/app_theme.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});
  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _idCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  bool _loading = false;
  String? _foundName;
  String? _foundUid;
  String? _error;

  @override
  void dispose() {
    _idCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _findUser() async {
    setState(() { _error = null; _foundName = null; _foundUid = null; });
    final id = int.tryParse(_idCtrl.text.trim());
    if (id == null) {
      setState(() => _error = 'Введите числовой ID');
      return;
    }
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .where('userId', isEqualTo: id)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) {
      setState(() => _error = 'Пользователь не найден');
      return;
    }
    final doc = snap.docs.first;
    setState(() {
      _foundName = doc.data()['name'] ?? 'Без имени';
      _foundUid = doc.id;
    });
  }

  Future<void> _send() async {
    if (_foundUid == null) return;
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Введите корректную сумму');
      return;
    }
    setState(() => _loading = true);
    final bank = context.read<BankProvider>();
    if (bank.mainBalance < amount) {
      setState(() { _error = 'Недостаточно средств'; _loading = false; });
      return;
    }

    // Списываем у отправителя
    final ok = await bank.payFromMain(amount, 'Перевод → $_foundName');
    if (!ok) {
      setState(() { _error = 'Ошибка перевода'; _loading = false; });
      return;
    }

    // Зачисляем получателю
    final db = FirebaseFirestore.instance;
    final receiverDoc = await db.collection('users').doc(_foundUid).get();
    final currentBalance = (receiverDoc.data()?['balance'] as num?)?.toDouble() ?? 0;
    await db.collection('users').doc(_foundUid).update({
      'balance': currentBalance + amount,
    });
    final txId = DateTime.now().millisecondsSinceEpoch.toString();
    await db.collection('users').doc(_foundUid).collection('transactions').doc(txId).set({
      'id': txId,
      'type': 'income',
      'amount': amount,
      'label': 'Входящий перевод',
      'walletId': null,
      'date': DateTime.now().toIso8601String(),
    });

    setState(() => _loading = false);
    _amountCtrl.clear();
    _idCtrl.clear();
    setState(() { _foundName = null; _foundUid = null; });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Переведено ${amount.toStringAsFixed(0)} ₸'),
      backgroundColor: SakuraColors.success,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watch<BankProvider>();
    return Scaffold(
      backgroundColor: SakuraColors.bg,
      appBar: AppBar(title: const Text('Перевод')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Баланс
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2D1B3D), Color(0xFF1A1A2E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: SakuraColors.pink.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Доступно для перевода',
                      style: TextStyle(color: SakuraColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text('${bank.mainBalance.toStringAsFixed(2)} ₸',
                      style: const TextStyle(
                          color: SakuraColors.textPrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 28),

            const Text('ID получателя',
                style: TextStyle(color: SakuraColors.textPrimary,
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _idCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: SakuraColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Введите ID пользователя',
                      hintStyle: TextStyle(color: SakuraColors.textHint),
                      filled: true,
                      fillColor: SakuraColors.card,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                      prefixIcon: const Icon(Icons.person_search_rounded,
                          color: SakuraColors.pink),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _findUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SakuraColors.pink,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Найти',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ],
            ),

            if (_foundName != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SakuraColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: SakuraColors.success.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: SakuraColors.success, size: 20),
                    const SizedBox(width: 10),
                    Text('Найден: $_foundName',
                        style: const TextStyle(
                            color: SakuraColors.success,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],

            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SakuraColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: SakuraColors.error.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_rounded,
                        color: SakuraColors.error, size: 20),
                    const SizedBox(width: 10),
                    Text(_error!,
                        style: const TextStyle(color: SakuraColors.error)),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
            const Text('Сумма перевода',
                style: TextStyle(color: SakuraColors.textPrimary,
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: SakuraColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Введите сумму',
                hintStyle: TextStyle(color: SakuraColors.textHint),
                filled: true,
                fillColor: SakuraColors.card,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
                suffixText: '₸',
                suffixStyle: const TextStyle(color: SakuraColors.pink),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading || _foundUid == null ? null : _send,
                icon: _loading
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send_rounded, color: Colors.white),
                label: Text(_loading ? 'Отправка...' : 'Перевести',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SakuraColors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}