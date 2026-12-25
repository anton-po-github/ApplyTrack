import 'dart:math' as math;

import 'package:apply_track/core/motion/app_motion.dart';
import 'package:apply_track/features/proposals/domain/proposal_stats.dart';
import 'package:apply_track/features/proposals/domain/proposal_status.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Bar lengths for the status bars, as fractions from 0.0 to 1.0.
///
/// The biggest count gets 1.0. Every other count is `count / biggest`.
/// - A zero or a negative count gives 0.0 (the server number is not
///   trusted, so a bad value never draws a bar).
/// - When the biggest count is 0 (or the list is empty), every fraction is
///   0.0. There is no division by 0.
///
/// The painter turns a fraction into pixels, because only it knows the width.
List<double> statusBarFractions(List<int> counts) {
  var biggest = 0;
  for (final count in counts) {
    if (count > biggest) {
      biggest = count;
    }
  }
  if (biggest == 0) {
    return List<double>.filled(counts.length, 0);
  }
  return <double>[
    for (final count in counts)
      if (count <= 0) 0 else count / biggest,
  ];
}

/// One row of the chart: the label, the count and the bar color.
typedef StatusBarEntry = ({String label, int count, Color color});

/// Six horizontal bars, one per [ProposalStatus]. Each bar is as long as
/// its count compared with the biggest count.
///
/// - The first time it shows, the bars grow from 0. They grow again when
///   a count changes. The same numbers (for example after a pull to
///   refresh) do not start it again.
/// - With reduced motion there is no growth (see [AppMotion.of]).
/// - The painted text is not in the semantics tree, on purpose. The status
///   cards on the same screen already say every number, so a screen reader
///   would read the data twice.
class StatusBars extends StatelessWidget {
  const new({required this.stats, super.key});

  static const double _barHeight = 12;
  static const double _minRowHeight = 32;

  final ProposalStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final labelStyle = theme.textTheme.bodyMedium!.copyWith(
      color: scheme.onSurface,
    );
    final countStyle = theme.textTheme.titleSmall!.copyWith(
      color: scheme.onSurface,
    );
    final entries = <StatusBarEntry>[
      for (final status in ProposalStatus.values)
        (
          label: status.label,
          // The server number is not trusted: a bad value is shown as 0.
          count: math.max(0, stats.countFor(status)),
          color: _colorFor(scheme, status),
        ),
    ];
    final counts = [for (final entry in entries) entry.count];
    final fractions = statusBarFractions(counts);

    // The text is painted, so we give the row the height it needs. The
    // height grows with the system font size.
    final fontSize = math.max(
      labelStyle.fontSize ?? 14,
      countStyle.fontSize ?? 14,
    );
    final rowHeight = math.max(
      _minRowHeight,
      textScaler.scale(fontSize) * 1.5 + 8,
    );

    // The boundary gives the chart its own layer. The animation repaints
    // only the chart, and nothing else on the screen repaints the chart.
    return RepaintBoundary(
      child: SizedBox(
        width: double.infinity,
        height: rowHeight * entries.length,
        child: TweenAnimationBuilder<double>(
          // A new key (new counts) starts the growth again from 0.
          key: ValueKey<String>(counts.join(',')),
          tween: Tween<double>(begin: 0, end: 1),
          duration: AppMotion.of(context, duration: AppMotion.chart),
          curve: Curves.easeOutCubic,
          builder: (context, progress, _) => CustomPaint(
            painter: StatusBarsPainter(
              entries: entries,
              fractions: fractions,
              progress: progress,
              trackColor: scheme.surfaceContainerHighest,
              labelStyle: labelStyle,
              countStyle: countStyle,
              textDirection: Directionality.of(context),
              textScaler: textScaler,
              barHeight: _barHeight,
              rowHeight: rowHeight,
            ),
          ),
        ),
      ),
    );
  }

  // Same families as ProposalStatusChip. Every status is named, so a new
  // status is a compile error here and not a wrong color.
  static Color _colorFor(ColorScheme scheme, ProposalStatus status) {
    return switch (status) {
      ProposalStatus.draft => scheme.outline,
      ProposalStatus.lost => scheme.error,
      ProposalStatus.sent ||
      ProposalStatus.viewed ||
      ProposalStatus.interview ||
      ProposalStatus.won => scheme.primary,
    };
  }
}

/// Draws the status bars on a [Canvas].
///
/// Each row has: label, gap, bar area (track + bar), gap, count.
/// The colors and text styles are parameters. The painter never reads the
/// theme.
///
/// Text is painted with [TextPainter]. A [TextPainter] must get `layout`
/// before `paint`: `layout` measures the text (width, height, line breaks).
/// We need the width of every label to know how much room the bars have.
class StatusBarsPainter extends CustomPainter {
  const new({
    required this.entries,
    required this.fractions,
    required this.progress,
    required this.trackColor,
    required this.labelStyle,
    required this.countStyle,
    required this.textDirection,
    required this.textScaler,
    required this.barHeight,
    required this.rowHeight,
  }) : assert(
         entries.length == fractions.length,
         'Every entry needs one fraction.',
       );

  /// Space between the label, the bars and the count.
  static const double gap = 12;

  /// A bar with a count above 0 is never shorter than this, so it stays
  /// visible next to a very big bar.
  static const double minBarWidth = 4;

  /// The label may take at most this share of the width. A longer label
  /// ends with an ellipsis.
  static const double maxLabelShare = 0.4;

  final List<StatusBarEntry> entries;

  /// One value from 0.0 to 1.0 per entry (see [statusBarFractions]).
  final List<double> fractions;

  /// From 0.0 (no bar) to 1.0 (full length). Used for the growth.
  final double progress;
  final Color trackColor;
  final TextStyle labelStyle;
  final TextStyle countStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final double barHeight;
  final double rowHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty || size.width <= 0) {
      return;
    }
    final labels = <TextPainter>[];
    final counts = <TextPainter>[];
    try {
      var labelColumn = 0.0;
      var countColumn = 0.0;
      for (final entry in entries) {
        final label = _layout(
          entry.label,
          labelStyle,
          size.width * maxLabelShare,
        );
        final count = _layout('${entry.count}', countStyle, size.width);
        labels.add(label);
        counts.add(count);
        labelColumn = math.max(labelColumn, label.width);
        countColumn = math.max(countColumn, count.width);
      }
      final barStart = labelColumn + gap;
      final barArea = math.max<double>(
        0,
        size.width - labelColumn - countColumn - 2 * gap,
      );

      // [start] and [extent] are measured from the start edge (left in
      // left-to-right text). This returns the real left x.
      double left(double start, double extent) {
        return textDirection == TextDirection.rtl
            ? size.width - start - extent
            : start;
      }

      final trackPaint = Paint()..color = trackColor;
      final barPaint = Paint();
      final radius = Radius.circular(barHeight / 2);
      for (var i = 0; i < entries.length; i++) {
        final centerY = i * rowHeight + rowHeight / 2;
        final label = labels[i];
        final count = counts[i];
        label.paint(
          canvas,
          Offset(left(0, label.width), centerY - label.height / 2),
        );
        count.paint(
          canvas,
          Offset(
            left(size.width - count.width, count.width),
            centerY - count.height / 2,
          ),
        );
        if (barArea <= 0) {
          continue;
        }
        final barTop = centerY - barHeight / 2;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left(barStart, barArea), barTop, barArea, barHeight),
            radius,
          ),
          trackPaint,
        );
        final fraction = fractions[i];
        if (fraction <= 0) {
          continue;
        }
        final full = math.min(
          barArea,
          math.max(minBarWidth, fraction * barArea),
        );
        final width = full * progress;
        if (width <= 0) {
          continue;
        }
        barPaint.color = entries[i].color;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left(barStart, width), barTop, width, barHeight),
            radius,
          ),
          barPaint,
        );
      }
    } finally {
      for (final painter in labels) {
        painter.dispose();
      }
      for (final painter in counts) {
        painter.dispose();
      }
    }
  }

  TextPainter _layout(String text, TextStyle style, double maxWidth) {
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
      ellipsis: '\u2026',
    )..layout(maxWidth: maxWidth);
  }

  /// Flutter asks this when the painter is replaced. Repaint only when
  /// a value we draw with has changed.
  @override
  bool shouldRepaint(StatusBarsPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      !listEquals(oldDelegate.fractions, fractions) ||
      !listEquals(oldDelegate.entries, entries) ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.labelStyle != labelStyle ||
      oldDelegate.countStyle != countStyle ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.textScaler != textScaler ||
      oldDelegate.barHeight != barHeight ||
      oldDelegate.rowHeight != rowHeight;
}
