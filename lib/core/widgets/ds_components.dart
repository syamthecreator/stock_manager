import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';

import '../theme/ds_colors.dart';
import '../theme/ds_theme.dart';
import '../theme/ds_tokens.dart';
import 'ds_hover.dart';

/// Elevated surface used for every dashboard panel.
class DsCard extends StatelessWidget {
  const DsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(DsSpace.xl),
    this.radius = DsRadius.xl,
    this.onTap,
    this.clip = false,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final bool clip;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final borderRadius = BorderRadius.circular(radius);
    final interactive = onTap != null;

    Widget content = Padding(padding: padding, child: child);
    if (interactive) {
      content = InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: content,
      );
    }

    return DsHoverBuilder(
      enabled: interactive,
      child: Material(type: MaterialType.transparency, child: content),
      builder: (context, hover, builtChild) => AnimatedContainer(
        duration: DsMotion.fast,
        curve: DsMotion.curve,
        transform: Matrix4.translationValues(0, hover ? -2 : 0, 0),
        decoration: BoxDecoration(
          color: c.surface,
          gradient: c.isDark
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: hover ? 0.045 : 0.025),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.25],
                )
              : null,
          borderRadius: borderRadius,
          border: Border.all(
            color: hover ? c.primary.withValues(alpha: 0.5) : c.border,
          ),
          boxShadow: shadow ? (hover ? c.liftedShadow : c.softShadow) : null,
        ),
        clipBehavior: clip ? Clip.antiAlias : Clip.none,
        child: builtChild,
      ),
    );
  }
}

/// Rounded square icon on a tinted background.
class DsIconTile extends StatelessWidget {
  const DsIconTile({
    super.key,
    required this.icon,
    required this.accent,
    this.size = 40,
  });

  final IconData icon;
  final DsAccent accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.soft,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: accent.line),
      ),
      child: Icon(icon, size: size * 0.48, color: accent.solid),
    );
  }
}

/// Small rounded label (status, badge, trend).
class DsPill extends StatelessWidget {
  const DsPill({
    super.key,
    required this.label,
    required this.accent,
    this.dot = false,
    this.icon,
    this.dense = false,
  });

  final String label;
  final DsAccent accent;
  final bool dot;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: accent.soft,
        borderRadius: BorderRadius.circular(DsRadius.pill),
        border: Border.all(color: accent.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: accent.solid,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: 12, color: accent.onSoft),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: dense ? 11 : 11.5,
                fontWeight: FontWeight.w700,
                color: accent.onSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section title with optional subtitle and trailing widget.
class DsSectionHeader extends StatelessWidget {
  const DsSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.dsText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.heading),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(subtitle!, style: t.caption),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}

/// Search input used for shop / article filtering.
class DsSearchField extends StatelessWidget {
  const DsSearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return TextField(
      style: t.body,
      cursorColor: c.primary,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(RemixIcons.search_line, size: 18, color: c.textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      onChanged: onChanged,
    );
  }
}

/// Segmented tab control (scrolls horizontally on narrow screens).
class DsSegmentedTabs extends StatelessWidget {
  const DsSegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(DsRadius.lg),
        border: Border.all(color: c.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < labels.length; i++)
              InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(DsRadius.md),
                child: AnimatedContainer(
                  duration: DsMotion.fast,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected == i ? c.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(DsRadius.md),
                    boxShadow: selected == i
                        ? [
                            BoxShadow(
                              color: c.shadow.withValues(
                                alpha: c.isDark ? 0.3 : 0.08,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    labels[i],
                    style: t.body.copyWith(
                      fontSize: 13,
                      fontWeight: selected == i
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: selected == i ? c.primary : c.textMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Selectable pill for branch filters, with optional inline edit / delete.
class DsChoicePill extends StatelessWidget {
  const DsChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final hasTools = onEdit != null || onDelete != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DsRadius.pill),
      child: AnimatedContainer(
        duration: DsMotion.fast,
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: hasTools ? 6 : 9,
        ),
        decoration: BoxDecoration(
          gradient: selected ? c.brandGradient : null,
          color: selected ? null : c.surface,
          borderRadius: BorderRadius.circular(DsRadius.pill),
          border: Border.all(color: selected ? c.primary : c.border),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: c.primaryStrong.withValues(
                      alpha: c.isDark ? 0.35 : 0.22,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: t.body.copyWith(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? c.onPrimary : c.textSecondary,
              ),
            ),
            if (onEdit != null) ...[
              const SizedBox(width: 8),
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(DsRadius.sm),
                child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(
                    RemixIcons.edit_line,
                    size: 14,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
            if (onDelete != null) ...[
              const SizedBox(width: 2),
              InkWell(
                onTap: onDelete,
                borderRadius: BorderRadius.circular(DsRadius.sm),
                child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(
                    RemixIcons.delete_bin_line,
                    size: 14,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Friendly empty / zero-data state.
class DsEmptyState extends StatelessWidget {
  const DsEmptyState({
    super.key,
    required this.icon,
    required this.accent,
    required this.title,
    required this.message,
    this.actions = const [],
  });

  final IconData icon;
  final DsAccent accent;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.35),
          radius: 0.9,
          colors: [
            accent.solid.withValues(alpha: c.isDark ? 0.09 : 0.06),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DsIconTile(icon: icon, accent: accent, size: 60),
                const SizedBox(height: 16),
                Text(title, style: t.heading, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(message, style: t.bodyMuted, textAlign: TextAlign.center),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Row wrapper that tints on hover (tables, lists).
class DsHoverRow extends StatelessWidget {
  const DsHoverRow({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    return DsHoverBuilder(
      child: child,
      builder: (context, hover, builtChild) => AnimatedContainer(
        duration: DsMotion.fast,
        color: hover ? c.surfaceHover : Colors.transparent,
        padding: padding,
        child: builtChild,
      ),
    );
  }
}

/// Up / down percentage indicator.
class DsTrend extends StatelessWidget {
  const DsTrend({super.key, required this.label, required this.positive});

  final String label;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    return DsPill(
      label: label,
      accent: positive ? c.success : c.warning,
      icon: positive ? RemixIcons.arrow_up_line : RemixIcons.arrow_down_line,
      dense: true,
    );
  }
}
