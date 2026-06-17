import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../../providers/bank_provider.dart';
import '../../theme/app_theme.dart';
import '../main_shell.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../services/pin_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _Petal {
  double x, y, speed, size, angle, drift, opacity;
  int colorIndex;
  _Petal(Random r)
      : x = r.nextDouble(),
        y = r.nextDouble() * -1.5,
        speed = 0.0003 + r.nextDouble() * 0.0007,
        size = 5 + r.nextDouble() * 9,
        angle = r.nextDouble() * pi * 2,
        drift = (r.nextDouble() - 0.5) * 0.0005,
        opacity = 0.5 + r.nextDouble() * 0.4,
        colorIndex = r.nextInt(4);
}



class _PetalPainter extends CustomPainter {
  final List<_Petal> petals;
  static const _colors = [
    Color(0xFFED9DB8),
    Color(0xFFD4698A),
    Color(0xFFCFB8F0),
    Color(0xFFE8B4C8),
  ];
  _PetalPainter(this.petals);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in petals) {
      paint.color = _colors[p.colorIndex].withValues(alpha: p.opacity);
      canvas.save();
      canvas.translate(p.x * size.width, p.y * size.height);
      canvas.rotate(p.angle);
      final path = Path()
        ..moveTo(0, -p.size)
        ..cubicTo(p.size * 0.8, -p.size * 0.8, p.size * 0.8,
            p.size * 0.2, 0, p.size * 0.6)
        ..cubicTo(-p.size * 0.8, p.size * 0.2, -p.size * 0.8,
            -p.size * 0.8, 0, -p.size)
        ..close();
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalPainter old) => true;
}

class _SakuraTreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final thick = Paint()
      ..color = const Color(0xFF7B4A6A).withValues(alpha: 0.8)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final thin = Paint()
      ..color = const Color(0xFF7B4A6A).withValues(alpha: 0.55)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final veryThin = Paint()
      ..color = const Color(0xFF7B4A6A).withValues(alpha: 0.4)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Главный ствол
    _drawCurve(canvas, thick, [
      Offset(size.width, size.height * 0.05),
      Offset(size.width * 0.85, size.height * 0.25),
      Offset(size.width * 0.72, size.height * 0.38),
      Offset(size.width * 0.58, size.height * 0.52),
    ]);

    // Ветка влево-вверх
    _drawCurve(canvas, thin, [
      Offset(size.width * 0.82, size.height * 0.22),
      Offset(size.width * 0.7, size.height * 0.15),
      Offset(size.width * 0.55, size.height * 0.18),
      Offset(size.width * 0.42, size.height * 0.14),
    ]);

    // Ветка вниз-влево
    _drawCurve(canvas, thin, [
      Offset(size.width * 0.7, size.height * 0.38),
      Offset(size.width * 0.58, size.height * 0.32),
      Offset(size.width * 0.44, size.height * 0.3),
      Offset(size.width * 0.32, size.height * 0.34),
    ]);

    // Маленькие веточки
    _drawCurve(canvas, veryThin, [
      Offset(size.width * 0.6, size.height * 0.16),
      Offset(size.width * 0.52, size.height * 0.08),
      Offset(size.width * 0.46, size.height * 0.05),
    ]);
    _drawCurve(canvas, veryThin, [
      Offset(size.width * 0.48, size.height * 0.15),
      Offset(size.width * 0.4, size.height * 0.22),
      Offset(size.width * 0.34, size.height * 0.2),
    ]);
    _drawCurve(canvas, veryThin, [
      Offset(size.width * 0.44, size.height * 0.3),
      Offset(size.width * 0.36, size.height * 0.22),
      Offset(size.width * 0.28, size.height * 0.18),
    ]);

    // Цветы
    final flowerPaint = Paint()..style = PaintingStyle.fill;
    final flowers = [
      [size.width * 0.42, size.height * 0.14, 8.0],
      [size.width * 0.52, size.height * 0.17, 7.0],
      [size.width * 0.38, size.height * 0.2, 6.0],
      [size.width * 0.46, size.height * 0.06, 6.0],
      [size.width * 0.55, size.height * 0.1, 7.0],
      [size.width * 0.32, size.height * 0.34, 8.0],
      [size.width * 0.38, size.height * 0.28, 7.0],
      [size.width * 0.44, size.height * 0.32, 6.0],
      [size.width * 0.28, size.height * 0.28, 6.0],
      [size.width * 0.28, size.height * 0.18, 7.0],
      [size.width * 0.35, size.height * 0.22, 6.0],
      [size.width * 0.62, size.height * 0.2, 7.0],
      [size.width * 0.68, size.height * 0.14, 8.0],
      [size.width * 0.75, size.height * 0.18, 6.0],
      [size.width * 0.88, size.height * 0.1, 7.0],
      [size.width * 0.92, size.height * 0.18, 6.0],
    ];

    for (final f in flowers) {
      _drawFlower(canvas, flowerPaint,
          Offset(f[0], f[1]), f[2]);
    }
  }

  void _drawCurve(Canvas canvas, Paint paint, List<Offset> pts) {
    if (pts.length < 2) return;
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    if (pts.length == 3) {
      path.quadraticBezierTo(pts[1].dx, pts[1].dy, pts[2].dx, pts[2].dy);
    } else {
      path.cubicTo(pts[1].dx, pts[1].dy, pts[2].dx, pts[2].dy,
          pts[3].dx, pts[3].dy);
    }
    canvas.drawPath(path, paint);
  }

  void _drawFlower(Canvas canvas, Paint paint, Offset c, double r) {
    const petalColors = [
      Color(0xFFEDA8C0),
      Color(0xFFE891B0),
      Color(0xFFCFB8F0),
      Color(0xFFF2C4D8),
      Color(0xFFD4698A),
    ];
    final ci = (c.dx * 2 + c.dy).toInt() % petalColors.length;
    paint.color = petalColors[ci].withValues(alpha: 0.88);
    for (int i = 0; i < 5; i++) {
      final a = (i * 2 * pi / 5) - pi / 2;
      canvas.drawCircle(
        Offset(c.dx + cos(a) * r * 0.65, c.dy + sin(a) * r * 0.65),
        r * 0.55,
        paint,
      );
    }
    paint.color = const Color(0xFFFCE4EC).withValues(alpha: 0.95);
    canvas.drawCircle(c, r * 0.28, paint);
  }

  @override
  bool shouldRepaint(_SakuraTreePainter old) => false;
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _random = Random();
  late List<_Petal> _petals;

  @override
  void initState() {
    super.initState();
    _petals = List.generate(35, (_) => _Petal(_random));
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 1))
      ..addListener(() {
        setState(() {
          for (final p in _petals) {
            p.y += p.speed;
            p.x += p.drift;
            p.angle += 0.005;
            if (p.y > 1.1) {
              p.y = -0.05;
              p.x = _random.nextDouble();
              p.opacity = 0.5 + _random.nextDouble() * 0.4;
            }
          }
        });
      })
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watch<BankProvider>();
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: SakuraColors.bg,
      body: Stack(
        children: [
          // Лепестки
          Positioned.fill(
            child: CustomPaint(painter: _PetalPainter(_petals)),
          ),
          // Дерево сакуры
          Positioned(
            top: 0,
            right: 0,
            width: sw * 0.78,
            height: 200,
            child: CustomPaint(painter: _SakuraTreePainter()),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _buildHeader(),
                  const SizedBox(height: 36),
                  _buildBalance(bank),
                  const SizedBox(height: 32),
                  _buildQuickActions(),
                  const SizedBox(height: 32),
                  _buildWallets(bank),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
  final bank = context.watch<BankProvider>();
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          GestureDetector(
            onTap: () => _showProfileMenu(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: SakuraColors.pink.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                    color: SakuraColors.pink.withValues(alpha: 0.45),
                    width: 1.5),
              ),
              child: const Icon(Icons.person_rounded,
                  color: SakuraColors.pink, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sakura Bank',
                  style: TextStyle(
                      color: SakuraColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(FirebaseAuth.instance.currentUser?.uid)
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const SizedBox();
                  final data = snap.data!.data() as Map<String, dynamic>?;
                  final userId = data?['userId'];
                  return Text('ID: ${userId ?? '—'}',
                      style: TextStyle(
                          color: SakuraColors.pink, fontSize: 11, fontWeight: FontWeight.w600));
                },
              ),
            ],
          ),
        ],
      ),
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: SakuraColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: SakuraColors.pink.withValues(alpha: 0.15)),
        ),
        child: Icon(Icons.notifications_outlined,
            color: SakuraColors.textSecondary, size: 20),
      ),
    ],
  );
}

void _showProfileMenu() {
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
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: SakuraColors.textHint,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Профиль',
              style: TextStyle(
                  color: SakuraColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.email_rounded,
                color: SakuraColors.pink),
            title: Text(
              context.read<ap.AuthProvider>().userEmail ?? '',
              style: const TextStyle(color: SakuraColors.textPrimary),
            ),
          ),
          const Divider(color: SakuraColors.cardAlt),
          ListTile(
            leading: const Icon(Icons.logout_rounded,
                color: SakuraColors.error),
            title: const Text('Выйти из аккаунта',
                style: TextStyle(color: SakuraColors.error)),
            onTap: () async {
             Navigator.pop(context);
               await PinService.clearPin();
               await context.read<ap.AuthProvider>().logout();
                context.read<BankProvider>().reset();
            },
          ),
        ],
      ),
    ),
  );
}

  Widget _buildBalance(BankProvider bank) {
    return Center(
      child: Column(
        children: [
          Text('Твой баланс',
              style: TextStyle(
                  color: SakuraColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 10),
          Text(
            '${bank.mainBalance.toStringAsFixed(2)} ₸',
            style: const TextStyle(
              color: SakuraColors.textPrimary,
              fontSize: 42,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
  final actions = [
    {'icon': Icons.call_split_rounded, 'label': 'Распределить', 'color': SakuraColors.success, 'tab': 1},
    {'icon': Icons.send_rounded, 'label': 'Перевести', 'color': SakuraColors.lavender, 'tab': 3},
    {'icon': Icons.qr_code_rounded, 'label': 'QR-оплата', 'color': SakuraColors.pink, 'tab': 2},
    {'icon': Icons.receipt_long_rounded, 'label': 'История', 'color': SakuraColors.warning, 'tab': 4},
  ];

  return Row(
    children: actions.map((a) {
      final color = a['color'] as Color;
      return Expanded(
        child: GestureDetector(
          onTap: () => MainShell.of(context)?.navigateTo(a['tab'] as int),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.28), width: 1.5),
            ),
            child: Column(
              children: [
                Icon(a['icon'] as IconData, color: color, size: 24),
                const SizedBox(height: 6),
                Text(a['label'] as String,
                    style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );
    }).toList(),
  );
}

  Widget _buildWallets(BankProvider bank) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Мои счета',
                style: TextStyle(
                    color: SakuraColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            Text('Все',
                style: TextStyle(
                    color: SakuraColors.pink,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 14),
        ...bank.wallets.map((w) {
          Color color;
          try {
            color =
                Color(int.parse(w.colorHex.replaceFirst('#', '0xFF')));
          } catch (_) {
            color = SakuraColors.pink;
          }
          const limit = 40000.0;
          final percent = (w.balance / limit).clamp(0.0, 1.0);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SakuraColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: color.withValues(alpha: 0.2)),
            ),
            child: Row(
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
                        style: const TextStyle(fontSize: 22)),
                  ),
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
                            '${(percent * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                                color: color,
                                fontSize: 13,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${w.balance.toStringAsFixed(0)} ₸',
                            style: TextStyle(
                                color: color,
                                fontSize: 13,
                                fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '/ ${limit.toStringAsFixed(0)} ₸',
                            style: TextStyle(
                                color: SakuraColors.textHint,
                                fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percent,
                          backgroundColor:
                              color.withValues(alpha: 0.15),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(color),
                          minHeight: 5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}