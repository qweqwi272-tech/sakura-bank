import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/bank_provider.dart';
import 'user_detail_screen.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: SakuraColors.bg,
        appBar: AppBar(
          title: const Text('Админ-панель'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: SakuraColors.error),
              onPressed: () async {
                await context.read<ap.AuthProvider>().logout();
                context.read<BankProvider>().reset();
              },
            ),
          ],
          bottom: const TabBar(
            indicatorColor: SakuraColors.pink,
            labelColor: SakuraColors.pink,
            unselectedLabelColor: SakuraColors.textHint,
            tabs: [
              Tab(text: 'Пользователи'),
              Tab(text: 'Транзакции'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _UsersTab(),
            _TransactionsTab(),
          ],
        ),
      ),
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: SakuraColors.pink));
        }
        final users = snap.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, i) {
            final data = users[i].data() as Map<String, dynamic>;
            final uid = users[i].id;
            final isBlocked = data['blocked'] == true;
            final isFrozen = data['frozen'] == true;
            final role = data['role'] ?? 'user';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SakuraColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isBlocked
                      ? SakuraColors.error.withValues(alpha: 0.4)
                      : isFrozen
                          ? SakuraColors.warning.withValues(alpha: 0.4)
                          : SakuraColors.pink.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: SakuraColors.pink.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.person_rounded,
                            color: SakuraColors.pink, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['name'] ?? 'Без имени',
                                style: const TextStyle(
                                    color: SakuraColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600)),
                            Text(data['email'] ?? '',
                                style: TextStyle(
                                    color: SakuraColors.textSecondary,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                      if (isBlocked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: SakuraColors.error.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Заблокирован',
                              style: TextStyle(
                                  color: SakuraColors.error, fontSize: 11)),
                        )
                      else if (isFrozen)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: SakuraColors.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Заморожен',
                              style: TextStyle(
                                  color: SakuraColors.warning, fontSize: 11)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(data['balance'] as num?)?.toStringAsFixed(0) ?? '0'} ₸',
                        style: const TextStyle(
                            color: SakuraColors.pink,
                            fontSize: 18,
                            fontWeight: FontWeight.w700),
                      ),
                      if (role != 'admin')
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UserDetailScreen(
                                  uid: uid, data: data),
                            ),
                          ),
                          child: const Text('Подробнее →',
                              style: TextStyle(color: SakuraColors.pink)),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _TransactionsTab extends StatelessWidget {
  const _TransactionsTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('transactions')
          .orderBy('date', descending: true)
          .limit(100)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: SakuraColors.pink));
        }
        final txs = snap.data!.docs;
        if (txs.isEmpty) {
          return Center(
            child: Text('Нет транзакций',
                style: TextStyle(color: SakuraColors.textHint)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: txs.length,
          itemBuilder: (context, i) {
            final data = txs[i].data() as Map<String, dynamic>;
            final type = data['type'] as String?;
            final isIncome = type == 'income';
            final isTransfer = type == 'transfer';
            final color = isIncome
                ? SakuraColors.success
                : isTransfer
                    ? SakuraColors.lavender
                    : SakuraColors.error;
            final prefix = isIncome ? '+' : isTransfer ? '↔' : '-';
            final date = DateTime.tryParse(data['date'] ?? '');

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SakuraColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: 0.15)),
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
                        Text(data['label'] ?? '',
                            style: const TextStyle(
                                color: SakuraColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                        Text(data['userEmail'] ?? '',
                            style: TextStyle(
                                color: SakuraColors.textHint, fontSize: 11)),
                        if (date != null)
                          Text(
                            '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(
                                color: SakuraColors.textHint, fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    '$prefix${(data['amount'] as num?)?.toStringAsFixed(0) ?? '0'} ₸',
                    style: TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}