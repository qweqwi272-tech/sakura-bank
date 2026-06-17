import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:convert';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/bank_provider.dart';
import '../../services/pin_service.dart';

class MerchantScreen extends StatefulWidget {
  const MerchantScreen({super.key});
  @override
  State<MerchantScreen> createState() => _MerchantScreenState();
}

class _MerchantScreenState extends State<MerchantScreen> {
  final _amountCtrl = TextEditingController();
  String? _qrData;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    setState(() => _userData = doc.data());
  }

  void _generateQr() {
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Введите сумму'),
        backgroundColor: SakuraColors.error,
      ));
      return;
    }
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final data = jsonEncode({
      'amount': amount,
      'label': _userData?['name'] ?? 'Магазин',
      'receiverId': uid,
      'timestamp': DateTime.now().toIso8601String(),
    });
    setState(() => _qrData = data);
  }

  @override
  Widget build(BuildContext context) {
    final balance = (_userData?['balance'] as num?)?.toDouble() ?? 0;
    final name = _userData?['name'] ?? 'Магазин';
    final category = _userData?['category'] ?? '';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: SakuraColors.bg,
        appBar: AppBar(
          title: Text(name),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: SakuraColors.error),
              onPressed: () async {
                await PinService.clearPin();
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
              Tab(text: 'QR-терминал'),
              Tab(text: 'История'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // QR TAB
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        Row(
                          children: [
                            const Icon(Icons.store_rounded, color: SakuraColors.pink, size: 18),
                            const SizedBox(width: 8),
                            Text(category, style: TextStyle(color: SakuraColors.textSecondary, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('${balance.toStringAsFixed(2)} ₸',
                            style: const TextStyle(
                                color: SakuraColors.textPrimary,
                                fontSize: 32,
                                fontWeight: FontWeight.w700)),
                        Text('Счёт магазина', style: TextStyle(color: SakuraColors.textHint, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Сумма к оплате',
                      style: TextStyle(color: SakuraColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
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
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      prefixIcon: const Icon(Icons.attach_money_rounded, color: SakuraColors.pink),
                      suffixText: '₸',
                      suffixStyle: const TextStyle(color: SakuraColors.pink),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _generateQr,
                      icon: const Icon(Icons.qr_code_rounded, color: Colors.white),
                      label: const Text('Создать QR', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SakuraColors.pink,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  if (_qrData != null) ...[
                    const SizedBox(height: 28),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                        child: Column(
                          children: [
                            QrImageView(data: _qrData!, version: QrVersions.auto, size: 200, backgroundColor: Colors.white),
                            const SizedBox(height: 12),
                            Text(name, style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w700)),
                            Text(
                              '${double.tryParse(_amountCtrl.text)?.toStringAsFixed(0)} ₸',
                              style: TextStyle(color: Colors.pink[400], fontSize: 24, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // ИСТОРИЯ TAB
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser?.uid)
                  .collection('transactions')
                  .orderBy('date', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: SakuraColors.pink));
                final txs = snap.data!.docs;
                if (txs.isEmpty) return Center(child: Text('Нет зачислений', style: TextStyle(color: SakuraColors.textHint)));
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: txs.length,
                  itemBuilder: (context, i) {
                    final tx = txs[i].data() as Map<String, dynamic>;
                    final date = DateTime.tryParse(tx['date'] ?? '');
                    final isIncome = tx['type'] == 'income';
                    final color = isIncome ? SakuraColors.success : SakuraColors.error;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: SakuraColors.card, borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                            child: Icon(isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: color, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tx['label'] ?? '', style: const TextStyle(color: SakuraColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                                if (date != null)
                                  Text('${date.day}.${date.month.toString().padLeft(2,'0')}.${date.year} ${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}',
                                      style: TextStyle(color: SakuraColors.textHint, fontSize: 11)),
                              ],
                            ),
                          ),
                          Text('${isIncome ? '+' : '-'}${(tx['amount'] as num?)?.toStringAsFixed(0)} ₸',
                              style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
