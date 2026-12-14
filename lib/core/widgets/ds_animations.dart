import 'package:material_ui/material_ui.dart';

/// Fade and slide-up entrance animation with an optional [delay] in ms.
///
/// Uses [TweenAnimationBuilder] so it stays stateless with zero `setState`.
class WsReveal extends StatelessWidget {
  const WsReveal({super.key, required this.child, this.delay = 0});

  final Widget child;
  final int delay;

  @override
  Widget build(BuildContext context) {
    const animMs = 500;
    final totalMs = animMs + delay;
    final start = delay == 0 ? 0.0 : delay / totalMs;
    final curve = Interval(start, 1.0, curve: Curves.easeOutCubic);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      builder: (context, raw, child) {
        final t = curve.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Animated integer counter that counts smoothly up to [value].
class WsCountUp extends StatelessWidget {
  const WsCountUp({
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
      builder: (context, v, _) => Text('${v.round()}$suffix', style: style),
    );
  }
}
