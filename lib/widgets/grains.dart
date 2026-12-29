import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models.dart';

void _grain(Canvas canvas, Offset c, double r, double angle, Paint paint) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(angle);
  canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 2.3, height: r * 1.35), paint);
  canvas.restore();
}

const _golden = 2.399963229728653;

/// Дневная цель: каждая собранная крупица закрашивает одно зерно спирали.
class GoalGrains extends StatelessWidget {
  const GoalGrains({
    super.key,
    required this.filled,
    required this.goal,
    required this.child,
    this.size = 176,
  });
  final int filled;
  final int goal;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: math.min(filled, goal).toDouble()),
        duration: still ? Duration.zero : const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, child) => CustomPaint(painter: _GoalPainter(v, goal), child: child),
        child: Center(child: child),
      ),
    );
  }
}

class _GoalPainter extends CustomPainter {
  _GoalPainter(this.filled, this.goal);
  final double filled;
  final int goal;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rOuter = size.width / 2;
    // Два ряда зёрен по кругу, каждое соответствует одной крупице цели.
    final rows = goal >= 10 ? 2 : 1;
    final perRow = (goal / rows).ceil();
    for (var i = 0; i < goal; i++) {
      final row = i % rows;
      final slot = i ~/ rows;
      final a = -math.pi / 2 + (slot + (row == 0 ? 0 : 0.5)) * 2 * math.pi / perRow;
      final rad = rOuter * (row == 0 ? 0.9 : 0.72);
      final g = math.min(rOuter * 0.088, math.pi * rad / perRow * 0.62);
      final on = (filled - i).clamp(0.0, 1.0);
      final paint = Paint()..color = Color.lerp(const Color(0x33FFFFFF), const Color(0xFFF0B13C), on)!;
      _grain(canvas, center + Offset(math.cos(a), math.sin(a)) * rad, g * (0.85 + 0.15 * on), a, paint);
    }
  }

  @override
  bool shouldRepaint(_GoalPainter old) => old.filled != filled || old.goal != goal;
}

/// Обложка курса: узор из зёрен, у каждого курса свой.
class CourseCover extends StatelessWidget {
  const CourseCover({super.key, required this.course, this.progress = 0, this.radius = 0});
  final Course course;
  final double progress;
  final double radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        painter: _CoverPainter(course.color, course.pattern, progress),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class _CoverPainter extends CustomPainter {
  _CoverPainter(this.color, this.pattern, this.progress);
  final Color color;
  final GrainPattern pattern;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final w = size.width, h = size.height;
    final g = math.max(2.6, math.min(w, h) * 0.034);
    final points = <(Offset, double)>[];
    switch (pattern) {
      case GrainPattern.spiral:
        for (var i = 1; i < 170; i++) {
          final a = i * _golden;
          points.add((Offset(w * .62, h * .55) + Offset(math.cos(a), math.sin(a)) * math.sqrt(i) * g * 2, a));
        }
      case GrainPattern.rows:
        final step = g * 3.6;
        for (var x = step / 2; x < w; x += step) {
          final top = h * (0.82 - 0.62 * x / w);
          for (var y = h - g * 2; y > top; y -= g * 2.4) {
            points.add((Offset(x, y), 0.0));
          }
        }
      case GrainPattern.wave:
        for (var row = 0; row < 7; row++) {
          for (var x = g; x < w; x += g * 3.3) {
            final p = x / w * math.pi * 3 + row * .45;
            points.add((Offset(x, h * (.2 + row * .11) + math.sin(p) * h * .1), math.cos(p) * .6));
          }
        }
      case GrainPattern.rings:
        for (var ring = 1; ring < 9; ring++) {
          final rad = ring * g * 3;
          final n = (2 * math.pi * rad / (g * 3.4)).floor();
          for (var i = 0; i < n; i++) {
            final a = i * 2 * math.pi / n;
            points.add((Offset(w * .66, h * .5) + Offset(math.cos(a), math.sin(a)) * rad, a + math.pi / 2));
          }
        }
      case GrainPattern.burst:
        for (var ray = 0; ray < 18; ray++) {
          final a = ray * math.pi / 9;
          for (var i = 2; i < 12; i++) {
            points.add((Offset(w * .6, h * .6) + Offset(math.cos(a), math.sin(a)) * (i * g * 2.7), a));
          }
        }
      case GrainPattern.scatter:
        final rnd = math.Random(11);
        for (var y = g * 2; y < h; y += g * 3.4) {
          for (var x = g * 2; x < w; x += g * 3.8) {
            points.add((
              Offset(x + rnd.nextDouble() * g, y + rnd.nextDouble() * g),
              rnd.nextDouble() * math.pi,
            ));
          }
        }
    }
    final visible = points.where((p) => (Offset.zero & size).inflate(g).contains(p.$1)).toList();
    final lit = (visible.length * progress).round();
    for (var i = 0; i < visible.length; i++) {
      final (o, a) = visible[i];
      _grain(canvas, o, g, a, Paint()..color = i < lit ? const Color(0xFFF0B13C) : const Color(0x40FFFFFF));
    }
  }

  @override
  bool shouldRepaint(_CoverPainter old) =>
      old.progress != progress || old.color != color || old.pattern != pattern;
}
