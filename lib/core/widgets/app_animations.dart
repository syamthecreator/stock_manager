import 'package:material_ui/material_ui.dart';

/// Fades and slides [child] upward into view after an optional [delay] in milliseconds.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.delay = 0});

  final Widget child;
  final int delay;

  @override
  Widget build(BuildContext context) {
    const animationDurationMs = 500;
    final totalDurationMs = animationDurationMs + delay;
    final intervalStart = delay == 0 ? 0.0 : delay / totalDurationMs;
    final curve = Interval(intervalStart, 1.0, curve: Curves.easeOutCubic);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalDurationMs),
      builder: (context, rawProgress, child) {
        final progress = curve.transform(rawProgress);
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - progress)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Animated integer counter that counts smoothly up to [value].
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.style,
    this.suffix = '',
  });

  final int value;
  final TextStyle style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, currentValue, _) =>
          Text('${currentValue.round()}$suffix', style: style),
    );
  }
}
