import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_palette.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _bg;
  late final Animation<double> _scale;
  late final Animation<double> _fade;
  late final Animation<double> _shine;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _bg = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();

    _scale = CurvedAnimation(parent: _intro, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _intro, curve: Curves.easeOut);
    _shine = CurvedAnimation(parent: _bg, curve: Curves.easeInOut);
    _intro.forward();

    _timer = Timer(const Duration(milliseconds: 1550), () {
      if (!mounted) return;
      context.go('/home');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    _bg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _bg,
        builder: (context, child) {
          final t = _bg.value * 2 * pi;
          final begin = Alignment(cos(t) * 0.25 - 0.65, sin(t) * 0.25 - 0.85);
          final end = Alignment(sin(t) * 0.25 + 0.75, cos(t) * 0.25 + 0.95);

          return Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: begin,
                      end: end,
                      colors: [
                        AppPalette.vividIndigo.withValues(alpha: 0.26),
                        AppPalette.vividPink.withValues(alpha: 0.18),
                        AppPalette.vividCyan.withValues(alpha: 0.12),
                        scheme.surface,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _BlobPainter(
                    t: _bg.value,
                    c1: AppPalette.vividViolet.withValues(alpha: 0.22),
                    c2: AppPalette.vividOrange.withValues(alpha: 0.18),
                    c3: AppPalette.vividCyan.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Center(
                child: FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _LogoTile(),
                        const SizedBox(height: 14),
                        _ShimmerText(
                          text: 'Notes & Test',
                          progress: _shine,
                          baseStyle: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                          baseColor: scheme.onSurface.withValues(alpha: 0.86),
                          shineColor: AppPalette.vividPink,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Preparing your study space…',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: 120,
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(999),
                            backgroundColor: scheme.outlineVariant.withValues(alpha: 0.55),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppPalette.vividIndigo,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LogoTile extends StatelessWidget {
  const _LogoTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      width: 88,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPalette.vividIndigo,
            AppPalette.vividPink,
            AppPalette.vividOrange,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppPalette.vividIndigo.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: const Icon(
        Icons.school_rounded,
        size: 46,
        color: Colors.white,
      ),
    );
  }
}

class _ShimmerText extends StatelessWidget {
  const _ShimmerText({
    required this.text,
    required this.progress,
    required this.baseStyle,
    required this.baseColor,
    required this.shineColor,
  });

  final String text;
  final Animation<double> progress;
  final TextStyle? baseStyle;
  final Color baseColor;
  final Color shineColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final p = progress.value;
        final dx = -0.7 + p * 1.7;
        final shader = LinearGradient(
          begin: Alignment(dx, 0),
          end: Alignment(dx + 0.8, 0),
          colors: [
            baseColor,
            shineColor.withValues(alpha: 0.92),
            baseColor,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 240, 40));

        return ShaderMask(
          shaderCallback: (_) => shader,
          blendMode: BlendMode.srcIn,
          child: Text(
            text,
            style: (baseStyle ?? const TextStyle(fontSize: 22))
                .copyWith(color: baseColor),
          ),
        );
      },
    );
  }
}

class _BlobPainter extends CustomPainter {
  _BlobPainter({
    required this.t,
    required this.c1,
    required this.c2,
    required this.c3,
  });

  final double t;
  final Color c1;
  final Color c2;
  final Color c3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    void blob({
      required double cx,
      required double cy,
      required double r,
      required Color color,
    }) {
      paint.color = color;
      final path = Path();
      const n = 10;
      for (var i = 0; i <= n; i++) {
        final a = (i / n) * 2 * pi;
        final wobble = 0.10 + 0.06 * sin(t * 2 * pi + a * 3);
        final rr = r * (1 + wobble);
        final x = cx + cos(a) * rr;
        final y = cy + sin(a) * rr;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }

    final w = size.width;
    final h = size.height;

    blob(
      cx: w * (0.25 + 0.06 * sin(t * 2 * pi)),
      cy: h * (0.28 + 0.05 * cos(t * 2 * pi)),
      r: min(w, h) * 0.18,
      color: c1,
    );
    blob(
      cx: w * (0.82 + 0.05 * cos(t * 2 * pi)),
      cy: h * (0.22 + 0.05 * sin(t * 2 * pi)),
      r: min(w, h) * 0.14,
      color: c2,
    );
    blob(
      cx: w * (0.62 + 0.05 * sin(t * 2 * pi)),
      cy: h * (0.78 + 0.06 * cos(t * 2 * pi)),
      r: min(w, h) * 0.22,
      color: c3,
    );
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.c1 != c1 ||
        oldDelegate.c2 != c2 ||
        oldDelegate.c3 != c3;
  }
}

