import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import '../../providers/bank_provider.dart';
import '../../theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key});
  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SakuraColors.bg,
      appBar: AppBar(
        title: const Text('QR Оплата'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: SakuraColors.pink,
          labelColor: SakuraColors.pink,
          unselectedLabelColor: SakuraColors.textHint,
          tabs: const [
            Tab(text: 'Терминал'),
            Tab(text: 'Сканер'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _TerminalTab(),
          _ScannerTab(),
        ],
      ),
    );
  }
}

class _TerminalTab extends StatefulWidget {
  const _TerminalTab();
  @override
  State<_TerminalTab> createState() => _TerminalTabState();
}

class _TerminalTabState extends State<_TerminalTab> {
  final _amountCtrl = TextEditingController();
  String? _qrData;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _generateQr() {
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Введите корректную сумму'),
        backgroundColor: SakuraColors.error,
      ));
      return;
    }
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final data = jsonEncode({
      'amount': amount,
      'label': 'Оплата по QR',
      'receiverId': uid,
      'timestamp': DateTime.now().toIso8601String(),
    });
    setState(() => _qrData = data);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Создать QR для оплаты',
              style: TextStyle(
                  color: SakuraColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 20),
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
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                      color: SakuraColors.pink.withValues(alpha: 0.5))),
              prefixIcon: const Icon(Icons.attach_money_rounded,
                  color: SakuraColors.pink),
              suffixText: '₸',
              suffixStyle: const TextStyle(color: SakuraColors.pink),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _generateQr,
              icon: const Icon(Icons.qr_code_rounded, color: Colors.white),
              label: const Text('Создать QR',
                  style: TextStyle(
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
          if (_qrData != null) ...[
            const SizedBox(height: 28),
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    QrImageView(
                      data: _qrData!,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${double.tryParse(_amountCtrl.text)?.toStringAsFixed(0)} ₸',
                      style: TextStyle(
                          color: Colors.pink[400],
                          fontSize: 24,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ===== СКАНЕР =====
class _ScannerTab extends StatefulWidget {
  const _ScannerTab();
  @override
  State<_ScannerTab> createState() => _ScannerTabState();
}

class _ScannerTabState extends State<_ScannerTab> {
  final MobileScannerController _controller = MobileScannerController();
  bool _scanned = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

 Future<void> _onDetect(BarcodeCapture capture) async {
  if (_scanned) return;
  final barcode = capture.barcodes.firstOrNull;
  if (barcode?.rawValue == null) return;

  _scanned = true;
  await _controller.stop();

 try {
    final data = jsonDecode(barcode!.rawValue!);
    final amount = (data['amount'] as num).toDouble();
    final label = data['label'] as String;
    final receiverId = data['receiverId'] as String?;
    _showPayDialog(amount, label, receiverId);
  } catch (_) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Неверный QR код'),
      backgroundColor: SakuraColors.error,
    ));
    setState(() => _scanned = false);
    await _controller.start();
  }
}

  Future<void> _showPayDialog(double amount, String label, String? receiverId) async {
  final bank = context.read<BankProvider>();
  final wallets = bank.wallets;
  String? selectedWalletId; 

  showModalBottomSheet(
    context: context,
    backgroundColor: SakuraColors.card,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => StatefulBuilder(
      builder: (ctx, setState) => Padding(
        padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: SakuraColors.pink.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.store_rounded,
                      color: SakuraColors.pink, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            color: SakuraColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    Text('Запрос на оплату',
                        style: TextStyle(
                            color: SakuraColors.textHint, fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                '${amount.toStringAsFixed(0)} ₸',
                style: const TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.5),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Списать с',
                style: TextStyle(
                    color: SakuraColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => setState(() => selectedWalletId = null),
              child: Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: selectedWalletId == null
                      ? SakuraColors.pink.withValues(alpha: 0.1)
                      : SakuraColors.bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: selectedWalletId == null
                          ? SakuraColors.pink
                          : SakuraColors.pink.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded,
                        color: SakuraColors.pink, size: 20),
                    const SizedBox(width: 10),
                    const Text('Основной счёт',
                        style: TextStyle(
                            color: SakuraColors.textPrimary, fontSize: 14)),
                    const Spacer(),
                    Text('${bank.mainBalance.toStringAsFixed(0)} ₸',
                        style: TextStyle(
                            color: SakuraColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),
            ...wallets.map((w) {
              Color color;
              try {
                color = Color(int.parse(w.colorHex.replaceFirst('#', '0xFF')));
              } catch (_) {
                color = SakuraColors.pink;
              }
              return GestureDetector(
                onTap: () => setState(() => selectedWalletId = w.id),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: selectedWalletId == w.id
                        ? color.withValues(alpha: 0.1)
                        : SakuraColors.bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: selectedWalletId == w.id
                            ? color
                            : color.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Text(w.emoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                      Text(w.name,
                          style: const TextStyle(
                              color: SakuraColors.textPrimary, fontSize: 14)),
                      const Spacer(),
                      Text('${w.balance.toStringAsFixed(0)} ₸',
                          style: TextStyle(
                              color: SakuraColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
             onPressed: () async {
                  double availableOnSelected;
                  String selectedName;
                  if (selectedWalletId == null) {
                    availableOnSelected = bank.mainBalance;
                    selectedName = 'Основной счёт';
                  } else {
                    final w = wallets.firstWhere((w) => w.id == selectedWalletId);
                    availableOnSelected = w.balance;
                    selectedName = w.name;
                  }

                  if (availableOnSelected < amount) {
                    final totalAvailable = bank.mainBalance +
                        bank.wallets.fold<double>(0, (s, w) => s + w.balance);
                    if (totalAvailable < amount) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Недостаточно средств на всех счетах'),
                        backgroundColor: SakuraColors.error,
                      ));
                      return;
                    }
                    final missing = amount - availableOnSelected;
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dCtx) => AlertDialog(
                        backgroundColor: SakuraColors.card,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        title: const Text('Не хватает средств',
                            style: TextStyle(color: SakuraColors.textPrimary)),
                        content: Text(
                          'На «$selectedName» не хватает ${missing.toStringAsFixed(0)} ₸. '
                          'Списать недостающую сумму с основного счёта и других категорий?',
                          style: const TextStyle(color: SakuraColors.textSecondary),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dCtx, false),
                            child: const Text('Отмена',
                                style: TextStyle(color: SakuraColors.textHint)),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(dCtx, true),
                            child: const Text('Да, добрать',
                                style: TextStyle(color: SakuraColors.pink)),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true) return;
                  }

                  final result = await bank.smartPay(
                    primaryWalletId: selectedWalletId,
                    amount: amount,
                    label: label,
                  );
                  final ok = result.success;

                  // Зачисляем получателю
                  if (ok && receiverId != null) {
                    final db = FirebaseFirestore.instance;
                    final receiverDoc = await db.collection('users').doc(receiverId).get();
                    if (receiverDoc.exists) {
                      final currentBalance = (receiverDoc.data()?['balance'] as num?)?.toDouble() ?? 0;
                      await db.collection('users').doc(receiverId).update({
                        'balance': currentBalance + amount,
                      });
                      final txId = DateTime.now().millisecondsSinceEpoch.toString();
                      await db.collection('users').doc(receiverId).collection('transactions').doc(txId).set({
                        'id': txId,
                        'type': 'income',
                        'amount': amount,
                        'label': 'Оплата от клиента: $label',
                        'walletId': null,
                        'date': DateTime.now().toIso8601String(),
                      });
                    }
                  }

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok ? 'Оплата прошла успешно!' : 'Недостаточно средств'),
                    backgroundColor: ok ? SakuraColors.success : SakuraColors.error,
                  ));
                  setState(() => _scanned = false);
                  await _controller.start();
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: SakuraColors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Оплатить',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    ),
 );
  if (_scanned) {
    setState(() => _scanned = false);
    await _controller.start();
  }
}

  @override
Widget build(BuildContext context) {
  return Column(
    children: [
      Expanded(
        child: Stack(
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
            ),
            Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: SakuraColors.pink, width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _scanned ? 'Обработка...' : 'Наведите камеру на QR код',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
}