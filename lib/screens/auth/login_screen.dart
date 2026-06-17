import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

const List<String> _merchantCategories = [
  'Еда',
  'Одежда',
  'Развлечения',
  'Транспорт',
  'Здоровье',
  'Другое',
];

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _isRegister = false;
  bool _isMerchant = false;
  String? _selectedCategory;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isRegister && _isMerchant && _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Выберите категорию магазина'),
        backgroundColor: SakuraColors.error,
      ));
      return;
    }

    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    String? error;

    if (_isRegister) {
      error = await auth.register(
        _emailCtrl.text.trim(),
        _passCtrl.text.trim(),
        _nameCtrl.text.trim(),
        role: _isMerchant ? 'merchant' : 'user',
        category: _isMerchant ? _selectedCategory : null,
      );
    } else {
      error = await auth.login(
          _emailCtrl.text.trim(),
          _passCtrl.text.trim());
    }

    setState(() => _loading = false);

    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error),
        backgroundColor: SakuraColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SakuraColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: SakuraColors.pink.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: SakuraColors.pink.withValues(alpha: 0.4),
                        width: 1.5),
                  ),
                  child: const Icon(Icons.account_balance_rounded,
                      color: SakuraColors.pink, size: 36),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text('Sakura Bank',
                    style: TextStyle(
                        color: SakuraColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1)),
              ),
              Center(
                child: Text(
                  _isRegister ? 'Создать аккаунт' : 'Войти в аккаунт',
                  style: TextStyle(
                      color: SakuraColors.textSecondary, fontSize: 14),
                ),
              ),
              const SizedBox(height: 40),

              if (_isRegister) ...[
                const Text('Тип аккаунта',
                    style: TextStyle(
                        color: SakuraColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildRoleOption(
                        label: 'Покупатель',
                        icon: Icons.person_rounded,
                        selected: !_isMerchant,
                        onTap: () => setState(() {
                          _isMerchant = false;
                          _selectedCategory = null;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildRoleOption(
                        label: 'Магазин',
                        icon: Icons.store_rounded,
                        selected: _isMerchant,
                        onTap: () => setState(() => _isMerchant = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildField(
                  _nameCtrl,
                  _isMerchant ? 'Название магазина' : 'Имя',
                  _isMerchant ? Icons.storefront_rounded : Icons.person_rounded,
                ),
                if (_isMerchant) ...[
                  const SizedBox(height: 16),
                  const Text('Категория магазина',
                      style: TextStyle(
                          color: SakuraColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _merchantCategories.map((cat) {
                      final selected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? SakuraColors.pink.withValues(alpha: 0.15)
                                : SakuraColors.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: selected
                                    ? SakuraColors.pink
                                    : SakuraColors.pink.withValues(alpha: 0.2),
                                width: selected ? 1.5 : 1),
                          ),
                          child: Text(cat,
                              style: TextStyle(
                                  color: selected
                                      ? SakuraColors.pink
                                      : SakuraColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
              ],

              _buildField(_emailCtrl, 'Email', Icons.email_rounded,
                  keyboard: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _buildField(_passCtrl, 'Пароль', Icons.lock_rounded,
                  obscure: true),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SakuraColors.pink,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _isRegister ? 'Зарегистрироваться' : 'Войти',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _isRegister = !_isRegister;
                    _isMerchant = false;
                    _selectedCategory = null;
                  }),
                  child: Text(
                    _isRegister
                        ? 'Уже есть аккаунт? Войти'
                        : 'Нет аккаунта? Зарегистрироваться',
                    style: const TextStyle(
                        color: SakuraColors.pink,
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleOption({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? SakuraColors.pink.withValues(alpha: 0.15)
              : SakuraColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected
                  ? SakuraColors.pink
                  : SakuraColors.pink.withValues(alpha: 0.2),
              width: selected ? 1.5 : 1),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: selected ? SakuraColors.pink : SakuraColors.textSecondary,
                size: 22),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    color: selected ? SakuraColors.pink : SakuraColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: keyboard,
      style: const TextStyle(color: SakuraColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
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
        prefixIcon: Icon(icon, color: SakuraColors.pink, size: 20),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }
}