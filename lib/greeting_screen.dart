import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Full-screen greeting shown when the app opens (birthdays, festivals).
// What it says, and when it shows, comes from the Supabase "greetings" table,
// so admins can switch greetings on and off without a new app build.

const Color _gold = Color(0xFFFFC94A);
const Color _deepGold = Color(0xFFD4A017);
const Color _blueTop = Color(0xFF0D47A1);
const Color _blueBottom = Color(0xFF062A63);

const Map<String, String> _continueText = {
  'te': 'కొనసాగించండి',
  'en': 'Continue',
  'hi': 'आगे बढ़ें',
};

// Returns the greeting that is live right now, or null if there is none
// (or if the phone is offline).
Future<Map<String, dynamic>?> loadActiveGreeting() async {
  try {
    return await Supabase.instance.client
        .from('greetings')
        .select()
        .order('starts_at', ascending: false)
        .limit(1)
        .maybeSingle()
        .timeout(const Duration(seconds: 8));
  } catch (_) {
    return null;
  }
}

class GreetingScreen extends StatefulWidget {
  const GreetingScreen({
    super.key,
    required this.greeting,
    required this.language,
  });

  final Map<String, dynamic> greeting;
  final String language;

  @override
  State<GreetingScreen> createState() => _GreetingScreenState();
}

class _GreetingScreenState extends State<GreetingScreen>
    with TickerProviderStateMixin {
  // Runs the falling confetti (time in seconds = value * 60).
  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  Timer? _autoClose;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _ring.repeat();
    _fall.forward();
    _autoClose = Timer(const Duration(seconds: 10), _close);
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _autoClose?.cancel();
    _fall.dispose();
    _intro.dispose();
    _ring.dispose();
    super.dispose();
  }

  String? _text(String field) {
    final value = widget.greeting['${field}_${widget.language}'] ??
        widget.greeting['${field}_en'];
    final text = value?.toString().trim();
    return (text == null || text.isEmpty) ? null : text;
  }

  @override
  Widget build(BuildContext context) {
    final person = _text('person');
    final title = _text('title') ?? '';
    final watermark = _text('watermark');
    final imageAsset = widget.greeting['image_asset']?.toString();

    final pop = CurvedAnimation(parent: _intro, curve: const Interval(0.0, 0.7, curve: Curves.elasticOut));
    final fadeText = CurvedAnimation(parent: _intro, curve: const Interval(0.45, 1.0, curve: Curves.easeOut));

    return Scaffold(
      key: const Key('greeting-screen'),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_blueTop, _blueBottom],
          ),
        ),
        child: Stack(
          children: [
            // Light "REBEL STAR" letters across the background
            if (watermark != null) Positioned.fill(child: _Watermark(text: watermark)),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: pop,
                        child: Column(
                          children: [
                            const SizedBox(
                              width: 74,
                              height: 46,
                              child: CustomPaint(painter: _CrownPainter()),
                            ),
                            const SizedBox(height: 6),
                            _GoldRingPhoto(ring: _ring, imageAsset: imageAsset),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      FadeTransition(
                        opacity: fadeText,
                        child: Column(
                          children: [
                            if (person != null)
                              Text(
                                person,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            const SizedBox(height: 10),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _gold,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                                shadows: [
                                  Shadow(color: Color(0x99000000), blurRadius: 8, offset: Offset(0, 2)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              '✦  ✦  ✦',
                              style: TextStyle(color: _gold, fontSize: 16, letterSpacing: 6),
                            ),
                            const SizedBox(height: 30),
                            OutlinedButton(
                              key: const Key('greeting-continue'),
                              onPressed: _close,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _gold,
                                side: const BorderSide(color: _gold, width: 1.5),
                                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                _continueText[widget.language] ?? 'Continue',
                                style: const TextStyle(fontSize: 17),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Confetti falling over everything (taps pass through it)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _ConfettiPainter(_fall)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// The photo inside a slowly turning gold ring.
class _GoldRingPhoto extends StatelessWidget {
  const _GoldRingPhoto({required this.ring, required this.imageAsset});

  final Animation<double> ring;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    const size = 210.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: ring,
            child: Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [_gold, Colors.white, _deepGold, _gold, Colors.white, _gold],
                ),
              ),
            ),
          ),
          Container(
            width: size - 14,
            height: size - 14,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: _blueBottom),
            padding: const EdgeInsets.all(4),
            child: ClipOval(
              child: imageAsset == null || imageAsset!.isEmpty
                  ? const _PhotoPlaceholder()
                  : Image.asset(
                      'assets/greetings/$imageAsset',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => const _PhotoPlaceholder(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// Shown until the real photo is added to assets/greetings/.
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0B3A86),
      alignment: Alignment.center,
      child: const Text(
        'VAB',
        style: TextStyle(color: _gold, fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: 4),
      ),
    );
  }
}

// Large, light, slanted words repeated across the background.
class _Watermark extends StatelessWidget {
  const _Watermark({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final line = List.filled(4, text).join('     ');
    return IgnorePointer(
      child: ClipRect(
        child: OverflowBox(
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: Transform.rotate(
            angle: -math.pi / 9,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 12; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Text(
                      line,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: _gold.withValues(alpha: 0.10),
                        fontSize: 46,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A simple gold crown.
class _CrownPainter extends CustomPainter {
  const _CrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()..color = _gold;
    final edge = Paint()
      ..color = _deepGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final crown = Path()
      ..moveTo(w * 0.06, h * 0.86)
      ..lineTo(w * 0.02, h * 0.28)
      ..lineTo(w * 0.28, h * 0.55)
      ..lineTo(w * 0.50, h * 0.10)
      ..lineTo(w * 0.72, h * 0.55)
      ..lineTo(w * 0.98, h * 0.28)
      ..lineTo(w * 0.94, h * 0.86)
      ..close();
    canvas.drawPath(crown, fill);
    canvas.drawPath(crown, edge);

    canvas.drawRRect(
      RRect.fromLTRBR(w * 0.06, h * 0.80, w * 0.94, h * 0.98, const Radius.circular(3)),
      fill,
    );
    final jewel = Paint()..color = Colors.white;
    for (final x in [0.02, 0.50, 0.98]) {
      canvas.drawCircle(Offset(w * x, h * (x == 0.50 ? 0.10 : 0.28)), w * 0.045, fill);
    }
    canvas.drawCircle(Offset(w * 0.50, h * 0.62), w * 0.06, jewel);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Gold, white and light-blue confetti pieces that fall, sway and spin.
class _Piece {
  _Piece(math.Random r)
      : x = r.nextDouble(),
        offset = r.nextDouble(),
        fallSeconds = 3.2 + r.nextDouble() * 2.6,
        size = 7 + r.nextDouble() * 6,
        sway = 8 + r.nextDouble() * 16,
        spin = r.nextDouble() * math.pi * 2,
        color = _confettiColors[r.nextInt(_confettiColors.length)];

  final double x;
  final double offset;
  final double fallSeconds;
  final double size;
  final double sway;
  final double spin;
  final Color color;
}

const List<Color> _confettiColors = [_gold, _deepGold, Colors.white, Color(0xFF90CAF9), _gold];

final List<_Piece> _pieces = () {
  final r = math.Random(16);
  return List<_Piece>.generate(55, (_) => _Piece(r));
}();

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = clock.value * 60;
    final paint = Paint();
    for (final p in _pieces) {
      final progress = (seconds / p.fallSeconds + p.offset) % 1.0;
      final y = progress * (size.height + 40) - 20;
      final x = p.x * size.width + math.sin((progress + p.offset) * math.pi * 4) * p.sway;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin + progress * math.pi * 6);
      paint.color = p.color.withValues(alpha: 0.9);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => false;
}
