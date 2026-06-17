import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';

class UserDetailScreen extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> data;

  const UserDetailScreen({
    super.key,
    required this.uid,
    required this.data,
  });

  Future<void> _topUp(BuildContext context) async {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: SakuraColors.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Пополнить баланс',
                style: TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: SakuraColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Сумма',
                hintStyle: TextStyle(color: SakuraColors.textHint),
                filled: true,
                fillColor: SakuraColors.bg,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                suffixText: '₸',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(ctrl.text);
                  if (amount == null || amount <= 0) return;
                  final db = FirebaseFirestore.instance;
                  final current = (data['balance'] as num?)?.toDouble() ?? 0;
                  await db.collection('users').doc(uid).update({
                    'balance': current + amount,
                  });
                  final txId = DateTime.now().millisecondsSinceEpoch.toString();
                  await db.collection('users').doc(uid).collection('transactions').doc(txId).set({
                    'id': txId,
                    'type': 'income',
                    'amount': amount,
                    'label': 'Пополнение администратором',
                    'walletId': null,
                    'date': DateTime.now().toIso8601String(),
                  });
                  await db.collection('transactions').doc(txId).set({
                    'id': txId,
                    'type': 'income',
                    'amount': amount,
                    'label': 'Пополнение администратором',
                    'walletId': null,
                    'date': DateTime.now().toIso8601String(),
                    'userId': uid,
                    'userEmail': data['email'],
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Пополнено на ${amount.toStringAsFixed(0)} ₸'),
                      backgroundColor: SakuraColors.success,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: SakuraColors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Пополнить',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    final isBlocked = data['blocked'] == true;
    final isFrozen = data['frozen'] == true;

    return Scaffold(
      backgroundColor: SakuraColors.bg,
      appBar: AppBar(
        title: Text(data['name'] ?? 'Пользователь'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Инфо пользователя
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
                border: Border.all(
                    color: SakuraColors.pink.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'] ?? '',
                      style: const TextStyle(
                          color: SakuraColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                  Text(data['email'] ?? '',
                      style: TextStyle(
                          color: SakuraColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 12),
                  Text(
                    '${(data['balance'] as num?)?.toStringAsFixed(2) ?? '0'} ₸',
                    style: const TextStyle(
                        color: SakuraColors.pink,
                        fontSize: 32,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Действия
            const Text('Управление',
                style: TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),

            // Пополнить
            _actionButton(
              icon: Icons.add_rounded,
              label: 'Пополнить баланс',
              color: SakuraColors.success,
              onTap: () => _topUp(context),
            ),
            const SizedBox(height: 10),

            // Заморозить/разморозить
            _actionButton(
              icon: isFrozen ? Icons.lock_open_rounded : Icons.ac_unit_rounded,
              label: isFrozen ? 'Разморозить операции' : 'Заморозить операции',
              color: SakuraColors.warning,
              onTap: () async {
                await db.collection('users').doc(uid).update({
                  'frozen': !isFrozen,
                });
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),

            // Заблокировать/разблокировать
            _actionButton(
              icon: isBlocked ? Icons.lock_open_rounded : Icons.block_rounded,
              label: isBlocked ? 'Разблокировать' : 'Заблокировать',
              color: SakuraColors.error,
              onTap: () async {
                await db.collection('users').doc(uid).update({
                  'blocked': !isBlocked,
                });
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 28),

            // Транзакции пользователя
            const Text('Транзакции',
                style: TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),

            StreamBuilder<QuerySnapshot>(
              stream: db
                  .collection('users')
                  .doc(uid)
                  .collection('transactions')
                  .orderBy('date', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: SakuraColors.pink));
                }
                final txs = snap.data!.docs;
                if (txs.isEmpty) {
                  return Center(
                    child: Text('Нет транзакций',
                        style: TextStyle(color: SakuraColors.textHint)),
                  );
                }
                return Column(
                  children: txs.map((doc) {
                    final tx = doc.data() as Map<String, dynamic>;
                    final type = tx['type'] as String?;
                    final isIncome = type == 'income';
                    final isTransfer = type == 'transfer';
                    final color = isIncome
                        ? SakuraColors.success
                        : isTransfer
                            ? SakuraColors.lavender
                            : SakuraColors.error;
                    final prefix = isIncome ? '+' : isTransfer ? '↔' : '-';
                    final date = DateTime.tryParse(tx['date'] ?? '');

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: SakuraColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: color.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isIncome
                                  ? Icons.arrow_downward_rounded
                                  : isTransfer
                                      ? Icons.swap_horiz_rounded
                                      : Icons.arrow_upward_rounded,
                              color: color,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tx['label'] ?? '',
                                    style: const TextStyle(
                                        color: SakuraColors.textPrimary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500)),
                                if (date != null)
                                  Text(
                                    '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                                    style: TextStyle(
                                        color: SakuraColors.textHint,
                                        fontSize: 11),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            '$prefix${(tx['amount'] as num?)?.toStringAsFixed(0) ?? '0'} ₸',
                            style: TextStyle(
                                color: color,
                                fontSize: 14,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}