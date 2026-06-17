import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/pin_service.dart';

enum PinMode { setup, verify }

class PinScreen extends StatefulWidget {
  final PinMode mode;
  final VoidCallback onSuccess;

  const PinScreen({
    super.key,
    required this.mode,
    required this.onSuccess,
  });

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _confirming = false;
  String? _error;

  void _onKey(String key) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += key;
      _error = null;
    });
    if (_pin.length == 4) {
      _handleComplete();
    }
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _handleComplete() async {
    if (widget.mode == PinMode.verify) {
      final saved = await PinService.getPin();
      if (_pin == saved) {
        widget.onSuccess();
      } else {
        setState(() {
          _error = 'Неверный пин-код';
          _pin = '';
        });
      }
    } else {
      if (!_confirming) {
        setState(() {
          _confirmPin = _pin;
          _pin = '';
          _confirming = true;
        });
      } else {
        if (_pin == _confirmPin) {
          await PinService.savePin(_pin);
          widget.onSuccess();
        } else {
          setState(() {
            _error = 'Пин-коды не совпадают';
            _pin = '';
            _confirmPin = '';
            _confirming = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SakuraColors.bg,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_rounded,
                color: SakuraColors.pink, size: 48),
            const SizedBox(height: 16),
            Text(
              widget.mode == PinMode.setup
                  ? _confirming
                      ? 'Подтвердите пин-код'
                      : 'Создайте пин-код'
                  : 'Введите пин-код',
              style: const TextStyle(
                  color: SakuraColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (_error != null)
              Text(_error!,
                  style: const TextStyle(
                      color: SakuraColors.error, fontSize: 14)),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                final filled = i < _pin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? SakuraColors.pink
                        : SakuraColors.card,
                    border: Border.all(
                        color: SakuraColors.pink.withValues(alpha: 0.5)),
                  ),
                );
              }),
            ),
            const SizedBox(height: 48),
            // Цифровая клавиатура
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Column(
                children: [
                  _buildRow(['1', '2', '3']),
                  const SizedBox(height: 16),
                  _buildRow(['4', '5', '6']),
                  const SizedBox(height: 16),
                  _buildRow(['7', '8', '9']),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const SizedBox(width: 72),
                      _buildKey('0'),
                      _buildDeleteKey(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((k) => _buildKey(k)).toList(),
    );
  }

  Widget _buildKey(String key) {
    return GestureDetector(
      onTap: () => _onKey(key),
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: SakuraColors.card,
          shape: BoxShape.circle,
          border: Border.all(
              color: SakuraColors.pink.withValues(alpha: 0.2)),
        ),
        child: Center(
          child: Text(key,
              style: const TextStyle(
                  color: SakuraColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _buildDeleteKey() {
    return GestureDetector(
      onTap: _onDelete,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: SakuraColors.card,
          shape: BoxShape.circle,
          border: Border.all(
              color: SakuraColors.pink.withValues(alpha: 0.2)),
        ),
        child: const Center(
          child: Icon(Icons.backspace_rounded,
              color: SakuraColors.textSecondary, size: 22),
        ),
      ),
    );
  }
}