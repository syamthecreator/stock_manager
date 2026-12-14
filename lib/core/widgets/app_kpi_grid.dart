import 'package:material_ui/material_ui.dart';
import 'package:stock_manager/core/widgets/app_common_widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';

/// Data for one statistic card.
class Kpi {
  const Kpi({
    required this.label,
    required this.value,
    required this.badge,
    required this.icon,
    required this.accent,
    this.subtext,
  });

  final String label;
  final String value;
  final String badge;
  final IconData icon;
  final Accent accent;
  final String? subtext;
}

/// Responsive grid of statistic cards: 4-up on desktop, 2-up on tablet,
/// 1-up on mobile. Cards in the same row always share the height of the
/// tallest card (no fixed heights).
class KpiGrid extends StatelessWidget {
  const KpiGrid({super.key, required this.items, this.spacing = 14});

  final List<Kpi> items;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final columns = w >= 900 ? 4 : (w >= 480 ? 2 : 1);
        final itemWidth = (w - spacing * (columns - 1)) / columns;
        final compact = itemWidth < 210;

        // Split items into rows of [columns].
        final rows = <List<Kpi>>[];
        for (var i = 0; i < items.length; i += columns) {
          rows.add(items.sublist(i, (i + columns).clamp(0, items.length)));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) SizedBox(height: spacing),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < columns; i++) ...[
                      if (i > 0) SizedBox(width: spacing),
                      Expanded(
                        child: i < rows[r].length
                            ? KpiCard(kpi: rows[r][i], compact: compact)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class KpiCard extends StatelessWidget {
  const KpiCard({super.key, required this.kpi, this.compact = false});

  final Kpi kpi;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return AppCard(
      padding: EdgeInsets.all(compact ? 14 : 18),
      radius: DsRadius.xl - 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  kpi.label,
                  style: t.caption.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: c.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Pill(label: kpi.badge, accent: kpi.accent, dense: true),
            ],
          ),
          SizedBox(height: compact ? 12 : 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    kpi.value,
                    style: t.display.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconTile(icon: kpi.icon, accent: kpi.accent, size: 34),
            ],
          ),
          // Takes any extra height so the footer sits at the card bottom
          // when a neighbouring card is taller.
          Expanded(
            child: kpi.subtext == null
                ? const SizedBox.shrink()
                : Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        kpi.subtext!,
                        style: t.caption.copyWith(
                          fontSize: 11.5,
                          color: c.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
