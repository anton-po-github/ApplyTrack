import 'dart:math' as math;

import 'package:apply_track/core/motion/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// A ring that shows a win rate. The arc starts at the top and goes
/// clockwise. The [child] sits in the center (the percent text).
///
/// The ring only draws and animates. It does not know what a proposal is.
/// - The first time it shows, the arc sweeps from 0 to [rate].
/// - When [rate] changes later, the arc moves from where it is.
/// - With reduced motion there is no sweep (see [AppMotion.of]).
/// - A null [rate] draws only the track.
class WinRateRing extends StatelessWidget {
  const new({required this.rate, required this.child, super.key});

  /// Width and height of the ring.
  static const double size = 96;

  static const double _strokeWidth = 10;

  /// From 0.0 to 1.0. Null means there is no win rate yet.
  final double? rate;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = rate ?? 0;
    final target = value.clamp(0, 1).toDouble();
    return SizedBox.square(
      dimension: size,
      // Its own layer: the sweep repaints only the ring, not the screen.
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: target),
          duration: AppMotion.of(context, duration: AppMotion.chart),
          curve: Curves.easeOutCubic,
          builder: (context, progress, inner) => CustomPaint(
            painter: WinRatePainter(
              progress: progress,
              trackColor: scheme.surfaceContainerHighest,
              progressColor: scheme.tertiary,
              strokeWidth: _strokeWidth,
            ),
            child: inner,
          ),
          // Built once. The animation does not rebuild it.
          child: Padding(
            padding: const EdgeInsets.all(_strokeWidth + 6),
            child: Center(
              // Big system fonts shrink the text, they do not overflow.
              child: FittedBox(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the ring on a [Canvas].
///
/// - [Canvas]: the surface we draw on. Flutter gives it to [paint].
/// - [Paint]: how to draw (color, stroke width, round ends).
/// - [Rect]: the box the circle fits in.
/// - [Offset]: a point (x, y) from the top-left corner.
///
/// The colors are parameters. The painter never reads the theme.
class WinRatePainter extends CustomPainter {
  const new({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  /// From 0.0 (nothing) to 1.0 (a full circle).
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    // The stroke grows half inside and half outside the circle line.
    // So the radius is smaller by half a stroke, and nothing is cut off.
    final radius = (size.shortestSide - strokeWidth) / 2;
    if (radius <= 0) {
      return;
    }
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);

    // A round cap with no sweep would still draw a dot. So draw nothing.
    if (progress <= 0) {
      return;
    }
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = progressColor;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arc);
  }

  /// Flutter asks this when the painter is replaced. Repaint only when
  /// a value we draw with has changed.
  @override
  bool shouldRepaint(WinRatePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
