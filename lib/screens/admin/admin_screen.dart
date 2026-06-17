import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/bank_provider.dart';
import '../../theme/app_theme.dart';
import '../../models/transaction_model.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _amountCtrl = TextEditingController();
  final _labelCtrl = TextEditingController();
  double _selectedAmount = 0;

  final _quickAmounts = [1000.0, 5000.0, 10000.0, 50000.0];

  @override
  void dispose() {
    _amountCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watch<BankProvider>();

    return Scaffold(
      backgroundColor: SakuraColors.bg,
      appBar: AppBar(title: const Text('Админ-панель')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Текущий баланс
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2D1B3D), Color(0xFF1A1A2E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: SakuraColors.pink.withValues(alpha: 0.3),
                    width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.admin_panel_settings_rounded,
                          color: SakuraColors.pink, size: 20),
                      const SizedBox(width: 8),
                      Text('Управление балансом',
                          style: TextStyle(
                              color: SakuraColors.textSecondary,
                              fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${bank.mainBalance.toStringAsFixed(2)} ₸',
                    style: const TextStyle(
                      color: SakuraColors.textPrimary,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                  Text('Текущий баланс',
                      style: TextStyle(
                          color: SakuraColors.textHint, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 28),

            const Text('Быстрое пополнение',
                style: TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.5,
              children: _quickAmounts.map((amount) {
                final isSelected = _selectedAmount == amount;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedAmount = amount;
                      _amountCtrl.text = amount.toStringAsFixed(0);
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? SakuraColors.pink.withValues(alpha: 0.15)
                          : SakuraColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: isSelected
                              ? SakuraColors.pink
                              : SakuraColors.pink.withValues(alpha: 0.2),
                          width: isSelected ? 1.5 : 1),
                    ),
                    child: Center(
                      child: Text(
                        '+${amount.toStringAsFixed(0)} ₸',
                        style: TextStyle(
                            color: isSelected
                                ? SakuraColors.pink
                                : SakuraColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            const Text('Своя сумма',
                style: TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: SakuraColors.textPrimary),
              onChanged: (_) => setState(() => _selectedAmount = 0),
              decoration: InputDecoration(
                hintText: 'Введите сумму',
                hintStyle: TextStyle(color: SakuraColors.textHint),
                filled: true,
                fillColor: SakuraColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                      color: SakuraColors.pink.withValues(alpha: 0.5)),
                ),
                suffixText: '₸',
                suffixStyle: const TextStyle(color: SakuraColors.pink),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _labelCtrl,
              style: const TextStyle(color: SakuraColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Назначение (необязательно)',
                hintStyle: TextStyle(color: SakuraColors.textHint),
                filled: true,
                fillColor: SakuraColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                      color: SakuraColors.pink.withValues(alpha: 0.5)),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final amount = double.tryParse(_amountCtrl.text);
                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Введите корректную сумму'),
                        backgroundColor: SakuraColors.error,
                      ),
                    );
                    return;
                  }
                  final label = _labelCtrl.text.isEmpty
                      ? 'Пополнение администратором'
                      : _labelCtrl.text;
                  await context.read<BankProvider>().topUp(amount, label);
                  _amountCtrl.clear();
                  _labelCtrl.clear();
                  setState(() => _selectedAmount = 0);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Баланс пополнен на ${amount.toStringAsFixed(0)} ₸'),
                      backgroundColor: SakuraColors.success,
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text('Пополнить баланс',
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
            const SizedBox(height: 16),

            // Последние пополнения
            const SizedBox(height: 8),
            const Text('Последние пополнения',
                style: TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ...bank.transactions
                .where((t) => t.type == TransactionType.income)
                .take(5)
                .map((tx) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: SakuraColors.card,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: SakuraColors.success.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.add_rounded,
                                color: SakuraColors.success, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tx.label,
                                    style: const TextStyle(
                                        color: SakuraColors.textPrimary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500)),
                                Text(
                                  '${tx.date.day}.${tx.date.month.toString().padLeft(2, '0')}.${tx.date.year}',
                                  style: TextStyle(
                                      color: SakuraColors.textHint,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '+${tx.amount.toStringAsFixed(0)} ₸',
                            style: const TextStyle(
                                color: SakuraColors.success,
                                fontSize: 15,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    )),
          ],
        ),
      ),
    );
  }
}