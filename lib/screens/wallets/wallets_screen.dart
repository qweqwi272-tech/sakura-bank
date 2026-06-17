import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/bank_provider.dart';
import '../../theme/app_theme.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bank = context.watch<BankProvider>();

    return Scaffold(
      backgroundColor: SakuraColors.bg,
      appBar: AppBar(
        title: const Text('Счета'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: SakuraColors.pink),
            onPressed: () => _showAddWallet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2D1B3D), Color(0xFF1A1A2E)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: SakuraColors.pink.withValues(alpha: 0.35),
                  width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: SakuraColors.pink.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: SakuraColors.pink,
                          size: 22),
                    ),
                    const SizedBox(width: 14),
                    const Text('Основной счёт',
                        style: TextStyle(
                            color: SakuraColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  '${bank.mainBalance.toStringAsFixed(2)} ₸',
                  style: const TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Доступный баланс',
                    style: TextStyle(
                        color: SakuraColors.textHint, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text('Категории',
              style: TextStyle(
                  color: SakuraColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          ...bank.wallets.map((w) {
            Color color;
            try {
              color = Color(int.parse(w.colorHex.replaceFirst('#', '0xFF')));
            } catch (_) {
              color = SakuraColors.pink;
            }
            const limit = 40000.0;
            final percent = (w.balance / limit).clamp(0.0, 1.0);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: SakuraColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                            child: Text(w.emoji,
                                style: const TextStyle(fontSize: 22))),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(w.name,
                                    style: const TextStyle(
                                        color: SakuraColors.textPrimary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600)),
                                Text(
                                    '${w.balance.toStringAsFixed(0)} ₸',
                                    style: TextStyle(
                                        color: color,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                    '${(percent * 100).toStringAsFixed(0)}% от лимита',
                                    style: TextStyle(
                                        color: SakuraColors.textHint,
                                        fontSize: 12)),
                                Text('/ ${limit.toStringAsFixed(0)} ₸',
                                    style: TextStyle(
                                        color: SakuraColors.textHint,
                                        fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percent,
                      backgroundColor: color.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _showTransfer(context, w.id, w.name),
                          icon: Icon(Icons.add_rounded,
                              size: 16, color: color),
                          label: Text('Пополнить',
                              style:
                                  TextStyle(color: color, fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                                color: color.withValues(alpha: 0.4)),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding:
                                const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showPay(
                              context, w.id, w.name, w.balance),
                          icon: const Icon(Icons.arrow_upward_rounded,
                              size: 16, color: SakuraColors.error),
                          label: const Text('Списать',
                              style: TextStyle(
                                  color: SakuraColors.error,
                                  fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                                color: SakuraColors.error
                                    .withValues(alpha: 0.4)),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding:
                                const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _showAddWallet(context),
            icon: const Icon(Icons.add_rounded, color: SakuraColors.pink),
            label: const Text('Добавить категорию',
                style: TextStyle(color: SakuraColors.pink)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                  color: SakuraColors.pink.withValues(alpha: 0.4)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showTransfer(BuildContext context, String walletId, String name) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: SakuraColors.card,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Перевод → $name',
                style: const TextStyle(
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
                suffixStyle:
                    const TextStyle(color: SakuraColors.pink),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(ctrl.text);
                  if (amount == null || amount <= 0) return;
                  final ok = await context
                      .read<BankProvider>()
                      .transferToWallet(walletId, amount);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                        ok ? 'Переведено!' : 'Недостаточно средств'),
                    backgroundColor: ok
                        ? SakuraColors.success
                        : SakuraColors.error,
                  ));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: SakuraColors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Перевести',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPay(BuildContext context, String walletId, String name,
      double balance) {
    final ctrl = TextEditingController();
    final labelCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: SakuraColors.card,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Списание из $name',
                style: const TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextField(
              controller: labelCtrl,
              style: const TextStyle(color: SakuraColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Назначение',
                hintStyle: TextStyle(color: SakuraColors.textHint),
                filled: true,
                fillColor: SakuraColors.bg,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 10),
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
                suffixStyle:
                    const TextStyle(color: SakuraColors.error),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(ctrl.text);
                  if (amount == null || amount <= 0) return;
                  final ok = await context
                      .read<BankProvider>()
                      .payFromWallet(
                          walletId,
                          amount,
                          labelCtrl.text.isEmpty
                              ? 'Оплата'
                              : labelCtrl.text);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                        ok ? 'Списано!' : 'Недостаточно средств'),
                    backgroundColor: ok
                        ? SakuraColors.success
                        : SakuraColors.error,
                  ));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: SakuraColors.error,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Списать',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddWallet(BuildContext context) {
    final nameCtrl = TextEditingController();
    String selectedEmoji = '💰';
    String selectedColor = '#E891B0';
    final emojis = ['💰','🛒','✈️','🎵','💊','🎓','🏠','🚗','👟','💄'];
    final colors = ['#E891B0','#B39DDB','#81DDFC','#6FCF97','#F2994A','#EB5757'];

    showModalBottomSheet(
      context: context,
      backgroundColor: SakuraColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24))),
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
              const Text('Новая категория',
                  style: TextStyle(
                      color: SakuraColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                style:
                    const TextStyle(color: SakuraColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Название',
                  hintStyle:
                      TextStyle(color: SakuraColors.textHint),
                  filled: true,
                  fillColor: SakuraColors.bg,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Иконка',
                  style: TextStyle(
                      color: SakuraColors.textSecondary,
                      fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: emojis
                    .map((e) => GestureDetector(
                          onTap: () =>
                              setState(() => selectedEmoji = e),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: selectedEmoji == e
                                  ? SakuraColors.pink
                                      .withValues(alpha: 0.2)
                                  : SakuraColors.bg,
                              borderRadius:
                                  BorderRadius.circular(12),
                              border: Border.all(
                                  color: selectedEmoji == e
                                      ? SakuraColors.pink
                                      : Colors.transparent),
                            ),
                            child: Center(
                                child: Text(e,
                                    style: const TextStyle(
                                        fontSize: 22))),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              const Text('Цвет',
                  style: TextStyle(
                      color: SakuraColors.textSecondary,
                      fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: colors
                    .map((c) {
                      final color = Color(
                          int.parse(c.replaceFirst('#', '0xFF')));
                      return GestureDetector(
                        onTap: () =>
                            setState(() => selectedColor = c),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: selectedColor == c
                                    ? Colors.white
                                    : Colors.transparent,
                                width: 2.5),
                          ),
                        ),
                      );
                    })
                    .toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.isEmpty) return;
                    await context.read<BankProvider>().addWallet(
                        nameCtrl.text,
                        selectedEmoji,
                        selectedColor);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SakuraColors.pink,
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Создать',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}