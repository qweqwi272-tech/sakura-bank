import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/bank_provider.dart';
import '../../models/transaction_model.dart';
import '../../theme/app_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bank = context.watch<BankProvider>();
    final txs = bank.transactions;

    final Map<String, List<TransactionModel>> grouped = {};
    for (final tx in txs) {
      final key = _dateLabel(tx.date);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    return Scaffold(
      backgroundColor: SakuraColors.bg,
      appBar: AppBar(title: const Text('История')),
      body: txs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_rounded,
                      color: SakuraColors.textHint, size: 48),
                  const SizedBox(height: 12),
                  Text('Нет транзакций',
                      style:
                          TextStyle(color: SakuraColors.textHint)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: grouped.entries.map((entry) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          bottom: 10, top: 4),
                      child: Text(entry.key,
                          style: TextStyle(
                              color: SakuraColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ),
                    ...entry.value.map((tx) => _buildTxItem(tx)),
                    const SizedBox(height: 8),
                  ],
                );
              }).toList(),
            ),
    );
  }

  Widget _buildTxItem(TransactionModel tx) {
    final isIncome = tx.type == TransactionType.income;
    final isTransfer = tx.type == TransactionType.transfer;
    final color = isIncome
        ? SakuraColors.success
        : isTransfer
            ? SakuraColors.lavender
            : SakuraColors.error;
    final icon = isIncome
        ? Icons.arrow_downward_rounded
        : isTransfer
            ? Icons.swap_horiz_rounded
            : Icons.arrow_upward_rounded;
    final prefix = isIncome ? '+' : isTransfer ? '↔' : '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SakuraColors.card,
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.label,
                    style: const TextStyle(
                        color: SakuraColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(
                  '${tx.date.hour.toString().padLeft(2, '0')}:${tx.date.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                      color: SakuraColors.textHint,
                      fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '$prefix${tx.amount.toStringAsFixed(0)} ₸',
            style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  String _dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return 'Сегодня';
    if (d == yesterday) return 'Вчера';
    const months = ['','января','февраля','марта','апреля','мая','июня','июля','августа','сентября','октября','ноября','декабря'];
    return '${date.day} ${months[date.month]}';
  }
}