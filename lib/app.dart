import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/pin_screen.dart';
import 'screens/admin_panel/admin_panel_screen.dart';
import 'providers/auth_provider.dart' as ap;
import 'providers/bank_provider.dart';
import 'services/biometric_service.dart';
import 'services/pin_service.dart';
import 'screens/merchant/merchant_screen.dart';

class SakuraBankApp extends StatelessWidget {
  const SakuraBankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sakura Bank',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: StreamBuilder<User?>(
        stream: context.read<ap.AuthProvider>().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: SakuraColors.bg,
              body: Center(
                child: CircularProgressIndicator(color: SakuraColors.pink),
              ),
            );
          }
          if (snapshot.hasData) {
            return _BiometricGate(
              child: StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(snapshot.data!.uid)
                    .snapshots(),
                builder: (context, userSnap) {
                  if (!userSnap.hasData || !userSnap.data!.exists) {
                    return const Scaffold(
                      backgroundColor: SakuraColors.bg,
                      body: Center(
                        child: CircularProgressIndicator(
                            color: SakuraColors.pink),
                      ),
                    );
                  }

                  final data =
                      userSnap.data!.data() as Map<String, dynamic>;
                  final balance =
                      (data['balance'] as num?)?.toDouble();
                  final role = data['role'] as String?;

                  if (balance != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      final bank = context.read<BankProvider>();
                      if (!bank.isLoaded) {
                        bank.load();
                      } else {
                        bank.updateBalance(balance);
                      }
                    });
                  }

                  if (role == 'admin') {
                    return const AdminPanelScreen();
                  }
                  if (role == 'merchant') {
                    return const MerchantScreen();
                  }
                  return const MainShell();
                },
              ),
            );
          }
          return const LoginScreen();
        },
      ),
    );
  }
}

class _BiometricGate extends StatefulWidget {
  final Widget child;
  const _BiometricGate({required this.child});

  @override
  State<_BiometricGate> createState() => _BiometricGateState();
}

class _BiometricGateState extends State<_BiometricGate>
    with WidgetsBindingObserver {
  bool _authenticated = false;
  bool _checking = false;
  bool _hasPin = false;
  bool _useBiometric = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      setState(() => _authenticated = false);
    }
  }

  Future<void> _init() async {
    final hasPin = await PinService.hasPin();
    final bioAvailable = await BiometricService.isAvailable();
    setState(() {
      _hasPin = hasPin;
      _useBiometric = bioAvailable;
    });

    if (!hasPin) {
      setState(() => _authenticated = false);
    } else if (bioAvailable) {
      setState(() => _useBiometric = true);
      Future.delayed(
          const Duration(milliseconds: 500), _checkBiometric);
    } else {
      setState(() => _authenticated = false);
    }
  }

  Future<void> _checkBiometric() async {
    if (_checking) return;
    setState(() => _checking = true);
    final result = await BiometricService.authenticate();
    setState(() {
      _authenticated = result;
      _checking = false;
      if (!result) _useBiometric = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated) return widget.child;

    if (!_hasPin) {
      return PinScreen(
        mode: PinMode.setup,
        onSuccess: () => setState(() {
          _hasPin = true;
          _authenticated = true;
        }),
      );
    }

    if (_useBiometric) {
      return Scaffold(
        backgroundColor: SakuraColors.bg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: SakuraColors.pink.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: SakuraColors.pink.withValues(alpha: 0.4),
                      width: 1.5),
                ),
                child: const Icon(Icons.fingerprint_rounded,
                    color: SakuraColors.pink, size: 40),
              ),
              const SizedBox(height: 24),
              const Text('Sakura Bank',
                  style: TextStyle(
                      color: SakuraColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Подтвердите личность',
                  style: TextStyle(
                      color: SakuraColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 32),
              if (_checking)
                const CircularProgressIndicator(color: SakuraColors.pink)
              else
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _checkBiometric,
                      icon: const Icon(Icons.fingerprint_rounded,
                          color: Colors.white),
                      label: const Text('Войти по отпечатку',
                          style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SakuraColors.pink,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () =>
                          setState(() => _useBiometric = false),
                      child: const Text('Войти по пин-коду',
                          style: TextStyle(color: SakuraColors.pink)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    }

    return PinScreen(
      mode: PinMode.verify,
      onSuccess: () => setState(() => _authenticated = true),
    );
  }
}