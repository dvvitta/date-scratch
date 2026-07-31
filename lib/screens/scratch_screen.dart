import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import '../providers/date_provider.dart';

class _Palette {
  static const bg = Color(0xFFF1EEF7);
  static const ink = Color(0xFF2E2438);
  static const muted = Color(0xFF8B84A0);
  static const shadowDark = Color(0xFFD3CEE0);
  static const shadowLight = Color(0xFFFFFFFF);
  static const foil = Color(0xFFDCD7E8);
  static const date = Color(0xFFD6486B);
}

class ScratchScreen extends StatefulWidget {
  const ScratchScreen({super.key});

  @override
  State<ScratchScreen> createState() => _ScratchScreenState();
}

class _ScratchScreenState extends State<ScratchScreen> {
  late ConfettiController _confettiController;

  // 1. Tambahkan GlobalKey untuk mengontrol Scratcher
  final GlobalKey<ScratcherState> _scratcherKey = GlobalKey<ScratcherState>();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  // 2. Fungsi untuk mengacak ulang kartu & mereset tampilan scratch
  void _resetScratch() {
    final dateProvider = Provider.of<DateProvider>(context, listen: false);

    // 1. Acak ulang kartu berdasarkan kategori yang sedang aktif saat ini
    dateProvider.getRandomCard(dateProvider.selectedCategory);

    // 2. Reset tampilan lapisan gosok ke posisi tertutup
    _scratcherKey.currentState?.reset(duration: const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    final card = Provider.of<DateProvider>(context).selectedCard;

    return Scaffold(
      backgroundColor: _Palette.bg,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  _Neumorphic(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(20),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(Icons.arrow_back_ios_new_rounded, color: _Palette.ink, size: 16),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Gesek Kartunya',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _Palette.ink,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Usap pakai jari sampai kartu terbuka semua',
                    style: TextStyle(fontSize: 13.5, color: _Palette.muted, height: 1.4),
                  ),

                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Neumorphic(
                              borderRadius: BorderRadius.circular(24),
                              width: 300,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Scratcher(
                                  key: _scratcherKey, // Pass GlobalKey ke Scratcher
                                  brushSize: 50,
                                  threshold: 40,
                                  color: _Palette.foil,
                                  onThreshold: () => _confettiController.play(),
                                  child: Container(
                                    height: 240,
                                    width: double.infinity,
                                    color: _Palette.bg,
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.all(28),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: _Palette.date,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        Text(
                                          card?.title ?? 'Kartu belum dipilih',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: _Palette.ink,
                                            height: 1.4,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),

                            // 3. Layout aksi bawah: Tombol 'Gosok Lagi' & 'Balik ke Menu'
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Tombol Retry / Gosok Lagi
                                _Neumorphic(
                                  onTap: _resetScratch,
                                  borderRadius: BorderRadius.circular(16),
                                  child: const SizedBox(
                                    width: 52,
                                    height: 52,
                                    child: Icon(
                                      Icons.refresh_rounded,
                                      color: _Palette.ink,
                                      size: 22,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Tombol Balik ke Menu
                                // _Neumorphic(
                                //   onTap: () => Navigator.pop(context),
                                //   borderRadius: BorderRadius.circular(16),
                                //   width: 194,
                                //   padding: const EdgeInsets.symmetric(vertical: 16),
                                //   child: const Center(
                                //     child: Text(
                                //       'Balik ke Menu',
                                //       style: TextStyle(
                                //         fontSize: 15,
                                //         fontWeight: FontWeight.w700,
                                //         color: _Palette.ink,
                                //       ),
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [_Palette.date, _Palette.ink],
            ),
          ],
        ),
      ),
    );
  }
}

class _Neumorphic extends StatefulWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;
  final double? width;
  final EdgeInsets padding;

  const _Neumorphic({
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.onTap,
    this.width,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<_Neumorphic> createState() => _NeumorphicState();
}

class _NeumorphicState extends State<_Neumorphic> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final raised = [
      BoxShadow(color: _Palette.shadowDark, offset: const Offset(7, 7), blurRadius: 16),
      BoxShadow(color: _Palette.shadowLight, offset: const Offset(-7, -7), blurRadius: 16),
    ];
    final pressed = [
      BoxShadow(color: _Palette.shadowDark.withOpacity(0.7), offset: const Offset(2, 2), blurRadius: 5),
      BoxShadow(color: _Palette.shadowLight.withOpacity(0.9), offset: const Offset(-2, -2), blurRadius: 5),
    ];

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      width: widget.width,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: _Palette.bg,
        borderRadius: widget.borderRadius,
        boxShadow: _pressed ? pressed : raised,
      ),
      child: widget.child,
    );

    if (widget.onTap == null) return content;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: content,
    );
  }
}