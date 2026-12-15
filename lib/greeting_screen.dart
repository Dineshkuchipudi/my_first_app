import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Full-screen greeting shown when the app opens (birthdays, festivals).
// What it says, and when it shows, comes from the Supabase "greetings" table,
// so admins can switch greetings on and off without a new app build.
//
// Layout: the photo fills the whole screen, the wishes sit at the bottom on a
// dark-blue fade, the watermark word (e.g. REBEL STAR) shows faintly behind the
// wishes, and confetti falls over everything.

const Color _gold = Color(0xFFFFC94A);
const Color _deepGold = Color(0xFFD4A017);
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
    // Only greetings that are live right now (admins can read future ones too,
    // so the time check is done here as well as in the database).
    final now = DateTime.now().toUtc().toIso8601String();
    return await Supabase.instance.client
        .from('greetings')
        .select()
        .eq('is_active', true)
        .lte('starts_at', now)
        .gt('ends_at', now)
        .order('starts_at', ascending: false)
        .limit(1)
        .maybeSingle()
        .timeout(const Duration(seconds: 8));
  } catch (_) {
    return null;
  }
}

// Admins and the owner: the next (or current) greeting, to preview before its day.
Future<Map<String, dynamic>?> loadGreetingForPreview() async {
  try {
    return await Supabase.instance.client
        .from('greetings')
        .select()
        .eq('is_active', true)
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
  // Wishes and crown appear.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  // Slow zoom on the photo.
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  // Falling confetti (time in seconds = value * 60).
  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );
  Timer? _autoClose;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _zoom.forward();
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
    _intro.dispose();
    _zoom.dispose();
    _fall.dispose();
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
    final screenHeight = MediaQuery.sizeOf(context).height;

    final crownPop = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    );
    final wishesIn = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      key: const Key('greeting-screen'),
      backgroundColor: _blueBottom,
      body: Stack(
        children: [
          // 1. The photo, full screen, with a slow zoom
          Positioned.fill(
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.0, end: 1.08).animate(
                CurvedAnimation(parent: _zoom, curve: Curves.easeOut),
              ),
              child: (imageAsset == null || imageAsset.isEmpty)
                  ? const _PhotoPlaceholder()
                  : Image.asset(
                      'assets/greetings/$imageAsset',
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.55),
                      errorBuilder: (context, error, stack) =>
                          const _PhotoPlaceholder(),
                    ),
            ),
          ),

          // 2. Dark-blue fade at the bottom so the wishes are easy to read
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: screenHeight * 0.55,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00062A63),
                      Color(0xB3062A63),
                      Color(0xEE062A63),
                      _blueBottom,
                    ],
                    stops: [0.0, 0.35, 0.65, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // 3. The wishes at the bottom, with the watermark faintly behind them
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: crownPop,
                      child: const SizedBox(
                        width: 64,
                        height: 40,
                        child: CustomPaint(painter: _CrownPainter()),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FadeTransition(
                      opacity: wishesIn,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.25),
                          end: Offset.zero,
                        ).animate(wishesIn),
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            if (watermark != null)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Center(
                                    child: OverflowBox(
                                      maxWidth: double.infinity,
                                      child: Text(
                                        watermark,
                                        maxLines: 1,
                                        softWrap: false,
                                        style: TextStyle(
                                          color: _gold.withValues(alpha: 0.16),
                                          fontSize: 68,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 6,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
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
                                      shadows: [
                                        Shadow(color: Color(0x99000000), blurRadius: 6),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: _gold,
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                    height: 1.3,
                                    shadows: [
                                      Shadow(color: Color(0xAA000000), blurRadius: 10, offset: Offset(0, 2)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  '✦  ✦  ✦',
                                  style: TextStyle(color: _gold, fontSize: 15, letterSpacing: 6),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FadeTransition(
                      opacity: wishesIn,
                      child: OutlinedButton(
                        key: const Key('greeting-continue'),
                        onPressed: _close,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _gold,
                          backgroundColor: const Color(0x33062A63),
                          side: const BorderSide(color: _gold, width: 1.5),
                          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          _continueText[widget.language] ?? 'Continue',
                          style: const TextStyle(fontSize: 17),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 4. Confetti falling over everything (taps pass through it)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ConfettiPainter(_fall)),
            ),
          ),
        ],
      ),
    );
  }
}

// Shown if the photo file is missing.
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0B3A86),
      alignment: const Alignment(0, -0.4),
      child: const Text(
        'VAB',
        style: TextStyle(color: _gold, fontSize: 64, fontWeight: FontWeight.bold, letterSpacing: 6),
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
    for (final x in [0.02, 0.50, 0.98]) {
      canvas.drawCircle(Offset(w * x, h * (x == 0.50 ? 0.10 : 0.28)), w * 0.045, fill);
    }
    canvas.drawCircle(Offset(w * 0.50, h * 0.62), w * 0.06, Paint()..color = Colors.white);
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
