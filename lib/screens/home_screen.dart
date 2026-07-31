import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../providers/date_provider.dart';
import 'scratch_screen.dart';

/// ---------------------------------------------------------------------
/// Palette — warm plum ink on soft lavender paper, with two accent hues
/// (terracotta for food, berry-rose for dates).
/// ---------------------------------------------------------------------
class _Palette {
  static const bg = Color(0xFFF7F4F9);
  static const ink = Color(0xFF261B2E);
  static const muted = Color(0xFF8B7F96);
  static const paper = Color(0xFFFFFFFF);
  static const hairline = Color(0xFFE9E3EE);

  static const food = Color(0xFFE8825A);
  static const foodSoft = Color(0xFFFCE7DC);
  static const date = Color(0xFFD6486B);
  static const dateSoft = Color(0xFFFBE1E7);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _playMusic();
  }

  void _playMusic() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('audio/backsound.mp3'));
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateProvider = Provider.of<DateProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: _Palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 28),
              const _Badge(),
              const SizedBox(height: 22),
              const Text(
                'Date Scratch',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: _Palette.ink,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Males mikir mau makan apa atau ke mana?\nTinggal gesek, langsung ketauan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: _Palette.muted,
                  height: 1.55,
                ),
              ),

              const Spacer(),

              _TicketCard(
                title: 'Laper Tapi Bingung',
                subtitle: 'Gesek, ketauan makan apa hari ini',
                iconBuilder: (color) => _FoodIcon(color: color),
                accent: _Palette.food,
                accentSoft: _Palette.foodSoft,
                stub: '01',
                onTap: () {
                  dateProvider.getRandomCard('food');
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ScratchScreen()),
                  );
                },
              ),

              const SizedBox(height: 18),

              _TicketCard(
                title: 'Bingung Mau Kemana',
                subtitle: 'Gesek, dapet ide jalan bareng',
                iconBuilder: (color) => _DateIcon(color: color),
                accent: _Palette.date,
                accentSoft: _Palette.dateSoft,
                stub: '02',
                onTap: () {
                  dateProvider.getRandomCard('date');
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ScratchScreen()),
                  );
                },
              ),

              const Spacer(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// Header mark — a little torn-ticket stub instead of an emoji or a
/// symmetric dice icon, kept slightly imperfect so it doesn't read as a
/// stock glyph.
class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: _Palette.paper,
        shape: BoxShape.circle,
        border: Border.all(color: _Palette.hairline, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _Palette.ink.withOpacity(0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: _Palette.ink.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: CustomPaint(painter: _TornTicketPainter()),
    );
  }
}

/// Small torn-ticket glyph, drawn by hand instead of pulled from an icon
/// font — a jagged top edge, a punched hole, one short scratch mark.
class _TornTicketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = _Palette.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width, h = size.height;
    final path = Path()..moveTo(w * 0.28, h * 0.34);
    // jagged torn edge along the top
    final zig = [0.36, 0.31, 0.44, 0.28, 0.52, 0.33, 0.60, 0.29, 0.68, 0.35];
    for (int i = 0; i < zig.length; i += 2) {
      path.lineTo(w * zig[i], h * zig[i + 1]);
    }
    path.lineTo(w * 0.72, h * 0.66);
    path.lineTo(w * 0.28, h * 0.66);
    path.close();
    canvas.drawPath(path, stroke);

    // punched hole
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), 2.6, Paint()..color = _Palette.ink);

    // scratch mark, off-center on purpose
    canvas.drawLine(Offset(w * 0.36, h * 0.72), Offset(w * 0.58, h * 0.6), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Hand-drawn noodle-bowl mark for the "food" card — a bowl arc with two
/// steam wisps, not a filled Material icon.
class _FoodIcon extends StatelessWidget {
  final Color color;
  const _FoodIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: const Size(24, 24), painter: _FoodIconPainter(color));
  }
}

class _FoodIconPainter extends CustomPainter {
  final Color color;
  _FoodIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;

    // bowl
    final bowl = Path()
      ..moveTo(w * 0.12, h * 0.52)
      ..quadraticBezierTo(w * 0.5, h * 0.92, w * 0.88, h * 0.52);
    canvas.drawPath(bowl, stroke);
    canvas.drawLine(Offset(w * 0.1, h * 0.5), Offset(w * 0.9, h * 0.5), stroke);

    // steam, two uneven wisps
    final steam1 = Path()
      ..moveTo(w * 0.38, h * 0.4)
      ..quadraticBezierTo(w * 0.3, h * 0.28, w * 0.4, h * 0.16);
    final steam2 = Path()
      ..moveTo(w * 0.6, h * 0.4)
      ..quadraticBezierTo(w * 0.7, h * 0.3, w * 0.58, h * 0.14);
    canvas.drawPath(steam1, stroke);
    canvas.drawPath(steam2, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => oldDelegate != this;
}

/// Hand-drawn slightly-lopsided heart for the "date" card, plus a small
/// spark off to the side — avoids the perfectly symmetric favorite_rounded
/// glyph.
class _DateIcon extends StatelessWidget {
  final Color color;
  const _DateIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: const Size(24, 24), painter: _DateIconPainter(color));
  }
}

class _DateIconPainter extends CustomPainter {
  final Color color;
  _DateIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width, h = size.height;

    final heart = Path()
      ..moveTo(w * 0.5, h * 0.82)
      ..cubicTo(w * 0.08, h * 0.52, w * 0.16, h * 0.14, w * 0.42, h * 0.2)
      ..cubicTo(w * 0.47, h * 0.22, w * 0.5, h * 0.3, w * 0.5, h * 0.34)
      ..cubicTo(w * 0.5, h * 0.28, w * 0.55, h * 0.18, w * 0.63, h * 0.17)
      ..cubicTo(w * 0.92, h * 0.13, w * 0.94, h * 0.5, w * 0.5, h * 0.82)
      ..close();
    canvas.drawPath(heart, stroke);

    // small spark, drawn off-axis
    final sparkCenter = Offset(w * 0.84, h * 0.2);
    canvas.drawLine(sparkCenter.translate(-4, 0), sparkCenter.translate(4, 0), stroke);
    canvas.drawLine(sparkCenter.translate(0, -4), sparkCenter.translate(0, 4), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => oldDelegate != this;
}

/// A raffle-ticket-shaped card: rounded rectangle with two semicircular
/// notches punched into the left and right edges, a stub number, and a
/// dashed perforation between the icon zone and the text zone. Pressing
/// it gives a light tactile scale-down for feedback.
class _TicketCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final Widget Function(Color color) iconBuilder;
  final Color accent;
  final Color accentSoft;
  final String stub;
  final VoidCallback onTap;

  const _TicketCard({
    required this.title,
    required this.subtitle,
    required this.iconBuilder,
    required this.accent,
    required this.accentSoft,
    required this.stub,
    required this.onTap,
  });

  @override
  State<_TicketCard> createState() => _TicketCardState();
}

class _TicketCardState extends State<_TicketCard> {
  bool _pressed = false;

  void _setPressed(bool v) => setState(() => _pressed = v);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: _Palette.ink.withOpacity(0.07),
                blurRadius: 28,
                spreadRadius: -6,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: _Palette.ink.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipPath(
            clipper: _TicketClipper(),
            child: Container(
              color: _Palette.paper,
              padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: widget.accentSoft,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: widget.iconBuilder(widget.accent),
                  ),
                  const SizedBox(width: 8),
                  CustomPaint(
                    size: const Size(1, 52),
                    painter: _DashedLinePainter(color: _Palette.hairline),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: _Palette.ink,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _Palette.muted,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.stub,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: widget.accent,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(Icons.arrow_forward_rounded,
                          color: widget.accent.withOpacity(0.55), size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cuts two semicircular "punch" notches into the left and right edges
/// of a rounded rectangle, producing the raffle-ticket silhouette.
class _TicketClipper extends CustomClipper<Path> {
  static const double notchRadius = 9;
  static const double corner = 22;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final midY = h / 2;

    final path = Path()
      ..moveTo(corner, 0)
      ..lineTo(w - corner, 0)
      ..arcToPoint(Offset(w, corner), radius: const Radius.circular(corner))
      ..lineTo(w, midY - notchRadius)
      ..arcToPoint(
        Offset(w, midY + notchRadius),
        radius: const Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(w, h - corner)
      ..arcToPoint(Offset(w - corner, h), radius: const Radius.circular(corner))
      ..lineTo(corner, h)
      ..arcToPoint(Offset(0, h - corner), radius: const Radius.circular(corner))
      ..lineTo(0, midY + notchRadius)
      ..arcToPoint(
        Offset(0, midY - notchRadius),
        radius: const Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(0, corner)
      ..arcToPoint(Offset(corner, 0), radius: const Radius.circular(corner))
      ..close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Thin vertical dashed perforation between the icon block and the text.
class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    const dash = 4.0;
    const gap = 4.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(0, (y + dash).clamp(0, size.height)), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}