import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';

/// Filled call-to-action button with brand gradient (or danger tint).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.disabled = false,
    this.compact = false,
    this.danger = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool disabled;
  final bool compact;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final enabled = !disabled && onPressed != null;
    final radius = BorderRadius.circular(DsRadius.md);
    final fg = enabled ? c.onPrimary : c.textMuted;

    final Decoration decoration = enabled
        ? BoxDecoration(
            gradient: danger
                ? LinearGradient(
                    colors: [
                      c.danger.solid,
                      Color.lerp(c.danger.solid, Colors.black, 0.12)!,
                    ],
                  )
                : c.brandGradient,
            borderRadius: radius,
          )
        : BoxDecoration(
            color: c.surfaceAlt,
            borderRadius: radius,
            border: Border.all(color: c.border),
          );

    return AnimatedContainer(
      duration: DsMotion.fast,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: (danger ? c.danger.solid : c.primaryStrong).withValues(
                    alpha: c.isDark ? 0.35 : 0.28,
                  ),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: decoration,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: radius,
            hoverColor: Colors.white.withValues(alpha: 0.08),
            splashColor: Colors.white.withValues(alpha: 0.18),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 16,
                vertical: compact ? 8 : 11,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: compact ? 15 : 17, color: fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.dsText.button.copyWith(
                        color: fg,
                        fontSize: compact ? 12.5 : 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary outlined button.
class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(DsRadius.md);
    final fg = enabled ? c.textPrimary : c.textMuted.withValues(alpha: 0.6);

    return Material(
      color: c.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: c.border),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: compact ? 8 : 11,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: compact ? 15 : 17,
                  color: enabled ? c.primary : fg,
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.dsText.button.copyWith(
                    color: fg,
                    fontSize: compact ? 12.5 : 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Square icon-only button with tooltip.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 40,
    this.iconSize = 18,
    this.color,
    this.bordered = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color? color;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final radius = BorderRadius.circular(DsRadius.md);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bordered ? c.surface : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: bordered ? Border.all(color: c.border) : null,
            ),
            child: Icon(icon, size: iconSize, color: color ?? c.textSecondary),
          ),
        ),
      ),
    );
  }
}
