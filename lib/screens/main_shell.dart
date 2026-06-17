import 'package:flutter/material.dart';
import 'home/home_screen.dart';
import 'wallets/wallets_screen.dart';
import 'history/history_screen.dart';
import 'qr/qr_screen.dart';
import 'transfer/transfer_screen.dart';
import '../theme/app_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static _MainShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<_MainShellState>();
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void navigateTo(int index) {
    setState(() => _index = index);
  }

  final _screens = const [
    HomeScreen(),
    WalletsScreen(),
    QrScreen(),
    TransferScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: SakuraColors.surface,
          border: Border(
            top: BorderSide(
                color: SakuraColors.pink.withValues(alpha: 0.15), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: navigateTo,
          backgroundColor: SakuraColors.surface,
          selectedItemColor: SakuraColors.pink,
          unselectedItemColor: SakuraColors.textHint,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded), label: 'Главная'),
            BottomNavigationBarItem(
                icon: Icon(Icons.account_balance_wallet_rounded),
                label: 'Счета'),
            BottomNavigationBarItem(
                icon: Icon(Icons.qr_code_rounded), label: 'QR'),
            BottomNavigationBarItem(
                icon: Icon(Icons.send_rounded), label: 'Перевести'),
            BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_rounded), label: 'История'),
          ],
        ),
      ),
    );
  }
}