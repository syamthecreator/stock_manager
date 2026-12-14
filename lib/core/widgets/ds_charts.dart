import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/ds_theme.dart';
import '../theme/ds_tokens.dart';

// ---------------------------------------------------------------------------
// DONUT CHART
// ---------------------------------------------------------------------------

class DsDonutSegment {
  const DsDonutSegment({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;
}

/// Interactive donut chart with a synced legend.
///
/// Hovering / tapping a slice or a legend row highlights it and shows its
/// value in the centre. Drawn with [CustomPainter] so it needs no chart
/// package.
class DsDonutChart extends StatefulWidget {
  const DsDonutChart({
    super.key,
    required this.segments,
    required this.centerCaption,
    this.size = 176,
    this.stroke = 18,
  });

  final List<DsDonutSegment> segments;
  final String centerCaption;
  final double size;
  final double stroke;

  @override
  State<DsDonutChart> createState() => _DsDonutChartState();
}

class _DsDonutChartState extends State<DsDonutChart> {
  final ValueNotifier<int> _active = ValueNotifier<int>(-1);

  int get _total => widget.segments.fold(0, (s, e) => s + e.value);

  @override
  void dispose() {
    _active.dispose();
    super.dispose();
  }

  void _setActive(int i) {
    if (i != _active.value) _active.value = i;
  }

  int _hit(Offset p) {
    final total = _total;
    if (total <= 0) return -1;
    final half = widget.size / 2;
    final dx = p.dx - half;
    final dy = p.dy - half;
    final dist = math.sqrt(dx * dx + dy * dy);
    final outer = half - 2;
    final inner = outer - widget.stroke - 10;
    if (dist < inner || dist > outer) return -1;
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;
    var acc = 0.0;
    for (var i = 0; i < widget.segments.length; i++) {
      acc += widget.segments[i].value / total * 2 * math.pi;
      if (angle <= acc && widget.segments[i].value > 0) return i;
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final total = _total;

    return ValueListenableBuilder<int>(
      valueListenable: _active,
      builder: (context, activeIndex, _) {
        final active =
            (activeIndex >= 0 && activeIndex < widget.segments.length)
            ? widget.segments[activeIndex]
            : null;

        final donut = TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: DsMotion.slow,
          curve: Curves.easeOutCubic,
          builder: (context, progress, _) {
            return MouseRegion(
              onHover: (e) => _setActive(_hit(e.localPosition)),
              onExit: (_) => _setActive(-1),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) {
                  final h = _hit(d.localPosition);
                  _setActive(h == activeIndex ? -1 : h);
                },
                child: SizedBox(
                  width: widget.size,
                  height: widget.size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: Size.square(widget.size),
                        painter: _DonutPainter(
                          segments: widget.segments,
                          progress: progress,
                          activeIndex: activeIndex,
                          track: c.surfaceAlt,
                          glowColor: c.primary,
                          stroke: widget.stroke,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(widget.stroke + 14),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${active?.value ?? total}',
                                style: t.display.copyWith(
                                  color: active?.color ?? c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                active?.label ?? widget.centerCaption,
                                textAlign: TextAlign.center,
                                style: t.caption,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );

        final legend = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.segments.length; i++)
              _DonutLegendRow(
                segment: widget.segments[i],
                total: total,
                active: activeIndex == i,
                dimmed: activeIndex >= 0 && activeIndex != i,
                onHover: (h) => _setActive(h ? i : -1),
                onTap: () => _setActive(activeIndex == i ? -1 : i),
              ),
          ],
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 440;
            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  donut,
                  const SizedBox(width: 28),
                  Expanded(child: legend),
                ],
              );
            }
            return Column(
              children: [
                Center(child: donut),
                const SizedBox(height: 18),
                legend,
              ],
            );
          },
        );
      },
    );
  }
}

class _DonutLegendRow extends StatelessWidget {
  const _DonutLegendRow({
    required this.segment,
    required this.total,
    required this.active,
    required this.dimmed,
    required this.onHover,
    required this.onTap,
  });

  final DsDonutSegment segment;
  final int total;
  final bool active;
  final bool dimmed;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final pct = total > 0 ? (segment.value / total * 100) : 0.0;
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DsRadius.sm),
        child: AnimatedOpacity(
          duration: DsMotion.fast,
          opacity: dimmed ? 0.45 : 1,
          child: AnimatedContainer(
            duration: DsMotion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: active ? c.surfaceAlt : Colors.transparent,
              borderRadius: BorderRadius.circular(DsRadius.sm),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: segment.color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    segment.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.body.copyWith(
                      fontSize: 13,
                      color: c.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${segment.value}', style: t.numberStrong),
                const SizedBox(width: 10),
                SizedBox(
                  width: 56,
                  height: 22,
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(DsRadius.sm - 2),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: (pct / 100).clamp(0.0, 1.0),
                            heightFactor: 1,
                            child: Container(
                              color: segment.color.withValues(alpha: 0.18),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          '${pct.toStringAsFixed(pct >= 10 || pct == 0 ? 0 : 1)}%',
                          textAlign: TextAlign.right,
                          style: t.caption.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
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
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.segments,
    required this.progress,
    required this.activeIndex,
    required this.track,
    required this.glowColor,
    required this.stroke,
  });

  final List<DsDonutSegment> segments;
  final double progress;
  final int activeIndex;
  final Color track;
  final Color glowColor;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - stroke / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle inner glow behind the ring
    canvas.drawCircle(
      center,
      radius - stroke * 0.35,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 1.4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
        ..color = glowColor.withValues(alpha: 0.08),
    );

    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );

    final total = segments.fold<int>(0, (s, e) => s + e.value);
    if (total <= 0) return;

    final nonZero = segments.where((s) => s.value > 0).length;
    final gap = nonZero > 1 ? 0.05 : 0.0;
    var start = -math.pi / 2;

    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      if (seg.value <= 0) continue;
      final full = seg.value / total * 2 * math.pi;
      final sweep = math.max(0.0, full - gap) * progress;
      final isActive = i == activeIndex;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? stroke + 5 : stroke
        ..strokeCap = StrokeCap.butt
        ..color = (activeIndex >= 0 && !isActive)
            ? seg.color.withValues(alpha: 0.4)
            : seg.color;
      canvas.drawArc(rect, start + gap / 2, sweep, false, paint);
      start += full;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.progress != progress ||
      old.activeIndex != activeIndex ||
      old.track != track ||
      old.stroke != stroke ||
      old.segments != segments;
}

// ---------------------------------------------------------------------------
// RING (circular progress)
// ---------------------------------------------------------------------------

/// Animated circular progress with centred content.
class DsRing extends StatelessWidget {
  const DsRing({
    super.key,
    required this.value,
    required this.color,
    required this.child,
    this.size = 88,
    this.stroke = 9,
  });

  final double value;
  final Color color;
  final Widget child;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: DsMotion.slow,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _RingPainter(
                value: v,
                color: color,
                track: c.surfaceAlt,
                stroke: stroke,
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(
      center: center,
      radius: size.shortestSide / 2 - stroke / 2,
    );
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (value <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.stroke != stroke;
}

// ---------------------------------------------------------------------------
// HORIZONTAL DUAL BARS
// ---------------------------------------------------------------------------

/// Animated horizontal bar.
class DsBar extends StatelessWidget {
  const DsBar({
    super.key,
    required this.ratio,
    required this.color,
    this.height = 8,
  });

  final double ratio;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: ratio.clamp(0.0, 1.0)),
      duration: DsMotion.slow,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Container(
        height: height,
        decoration: BoxDecoration(
          color: c.surfaceAlt,
          borderRadius: BorderRadius.circular(DsRadius.pill),
        ),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: v,
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(DsRadius.pill),
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of the "sent vs sold" comparison chart.
class DsDualBarRow extends StatelessWidget {
  const DsDualBarRow({
    super.key,
    required this.label,
    required this.firstValue,
    required this.secondValue,
    required this.maxValue,
    required this.firstColor,
    required this.secondColor,
    required this.firstName,
    required this.secondName,
    this.unit = 'pcs',
  });

  final String label;
  final int firstValue;
  final int secondValue;
  final int maxValue;
  final Color firstColor;
  final Color secondColor;
  final String firstName;
  final String secondName;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final max = maxValue <= 0 ? 1 : maxValue;
    final pct = firstValue > 0 ? (secondValue / firstValue * 100).round() : 0;

    return Tooltip(
      message:
          '$firstName: $firstValue $unit  •  $secondName: $secondValue $unit',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$secondValue / $firstValue $unit',
                style: t.caption.copyWith(
                  color: c.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$pct%',
                style: t.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: c.success.onSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          DsBar(ratio: firstValue / max, color: firstColor),
          const SizedBox(height: 4),
          DsBar(ratio: secondValue / max, color: secondColor),
        ],
      ),
    );
  }
}

/// Small coloured dot + label legend item.
class DsLegendDot extends StatelessWidget {
  const DsLegendDot({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.dsText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: t.caption),
      ],
    );
  }
}
