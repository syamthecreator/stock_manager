import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:stock_manager/core/theme/app_colors.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';
import 'package:stock_manager/core/provider/stock_manager_provider.dart';

import 'package:stock_manager/core/theme/app_theme.dart';
import 'package:stock_manager/core/theme/design_tokens.dart';
import 'package:stock_manager/core/widgets/app_animations.dart';
import 'package:stock_manager/core/widgets/app_charts.dart';
import 'package:stock_manager/core/widgets/app_common_widgets.dart';

/// Premium animated overview: hero summary, KPI tiles, charts,
class WsOverviewDashboard extends StatelessWidget {
  const WsOverviewDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final provider = context.watch<WholesaleStockProvider>();

    final globalSummary = provider.computeGlobalSummary();
    final metrics = StockMetrics.fromRows(globalSummary);
    final globalSent = metrics.sent;
    final globalSold = metrics.totalSold;
    final globalBal = metrics.invoicedBalance;
    final sellThrough = metrics.sellThroughPercent;
    final attention = globalSummary
        .where((r) => r.status != StockItemStatus.healthy)
        .toList();
    final alertCount = attention.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackCharts = constraints.maxWidth < 900;
        final healthCard = _StockHealthCard(rows: globalSummary);

        final kpis = <_OverviewKpi>[
          _OverviewKpi(
            label: 'Total Dispatched',
            value: globalSent,
            badge: '${provider.invoices.length} invoices',
            icon: RemixIcons.truck_line,
            accent: c.info,
            ratio: 1,
            subtext: provider.invoices.isEmpty
                ? 'Awaiting first invoice upload'
                : 'Across ${provider.branches.length} tracked branches',
          ),
          _OverviewKpi(
            label: 'Net Sold by Shops',
            value: globalSold,
            badge: '$sellThrough% sell-through',
            icon: RemixIcons.shopping_bag_3_line,
            accent: c.success,
            ratio: metrics.sellThroughRatio,
            subtext: globalSold == 0
                ? 'Upload CSV / XLSX sales report'
                : (metrics.previousDeliverySold > 0
                      ? '${metrics.invoicedSold} invoiced • ${metrics.previousDeliverySold} prev. delivery'
                      : 'Net of customer returns'),
          ),
          _OverviewKpi(
            label: 'Remaining at Shops',
            value: globalBal,
            badge: '${metrics.invoicedSkuCount} invoiced SKUs',
            icon: RemixIcons.stack_line,
            accent: c.violet,
            ratio: globalSent > 0 ? (globalBal / globalSent) : 0,
            subtext: globalSummary.isEmpty
                ? 'No SKU inventory tracked yet'
                : (metrics.previousDeliveryCount > 0
                      ? 'Excludes ${metrics.previousDeliveryCount} prev. delivery SKUs'
                      : 'Calculated live from reports'),
          ),
          _OverviewKpi(
            label: 'Attention Required',
            value: alertCount,
            unit: '',
            badge: alertCount > 0 ? 'Low / Unmatched' : 'All healthy',
            icon: RemixIcons.error_warning_line,
            accent: alertCount > 0 ? c.warning : c.success,
            ratio: globalSummary.isEmpty
                ? 0
                : alertCount / globalSummary.length,
            subtext: alertCount > 0
                ? 'Review low stock or mismatches'
                : 'No restock alerts right now',
          ),
        ];

        return ListView(
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            Reveal(
              delay: 0,
              child: _HeroCard(
                sent: globalSent,
                sold: globalSold,
                balance: globalBal,
                sellThrough: sellThrough,
                shopCount: provider.shops.length,
                branchCount: provider.branches.length,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, box) {
                const spacing = 14.0;
                final w = box.maxWidth;
                final cols = w >= 900 ? 4 : (w >= 480 ? 2 : 1);
                final itemW = (w - spacing * (cols - 1)) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (var i = 0; i < kpis.length; i++)
                      SizedBox(
                        width: itemW,
                        child: Reveal(
                          delay: 90 + i * 70,
                          child: _KpiTile(kpi: kpis[i]),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            if (stackCharts) ...[
              Reveal(delay: 380, child: healthCard),
            ] else
              Reveal(
                delay: 380,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Expanded(flex: 5, child: healthCard)],
                ),
              ),
            const SizedBox(height: 22),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------
// HERO
// ---------------------------------------------------------------------------

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.sent,
    required this.sold,
    required this.balance,
    required this.sellThrough,
    required this.shopCount,
    required this.branchCount,
  });

  final int sent;
  final int sold;
  final int balance;
  final int sellThrough;
  final int shopCount;
  final int branchCount;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final ratio = sent > 0 ? (sold / sent).clamp(0.0, 1.0) : 0.0;

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            Pill(
              label: 'Live overview',
              accent: c.success,
              dot: true,
              dense: true,
            ),
            Pill(
              label: '$shopCount shops • $branchCount branches',
              accent: c.info,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('${_greeting()} 👋', style: t.caption),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            CountUp(
              value: balance,
              style: t.display.copyWith(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: c.textPrimary,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(width: 8),
            Text('pcs on shop shelves', style: t.bodyMuted),
          ],
        ),
        const SizedBox(height: 18),
        _FlowBar(sold: sold, balance: balance),
        const SizedBox(height: 10),
        Wrap(
          spacing: 18,
          runSpacing: 6,
          children: [
            LegendDot(label: 'Sold  $sold', color: c.success.solid),
            LegendDot(label: 'Remaining  $balance', color: c.violet.solid),
            LegendDot(label: 'Dispatched  $sent', color: c.info.solid),
          ],
        ),
      ],
    );

    final ring = Ring(
      value: ratio,
      color: c.primary,
      size: 112,
      stroke: 11,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CountUp(
            value: sellThrough,
            suffix: '%',
            style: t.heading.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text('sell-through', style: t.caption.copyWith(fontSize: 10.5)),
        ],
      ),
    );

    return AppCard(
      padding: const EdgeInsets.all(24),
      radius: DsRadius.xl + 4,
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -80,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      c.primary.withValues(alpha: c.isDark ? 0.22 : 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth < 560) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    info,
                    const SizedBox(height: 20),
                    Center(child: ring),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 28),
                  ring,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Stacked "sold vs remaining" bar that grows in.
class _FlowBar extends StatelessWidget {
  const _FlowBar({required this.sold, required this.balance});

  final int sold;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final soldF = sold < 0 ? 0 : sold;
    final balF = balance < 0 ? 0 : balance;
    final empty = soldF + balF == 0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(DsRadius.pill),
      child: Container(
        height: 12,
        color: c.surfaceAlt,
        alignment: Alignment.centerLeft,
        child: empty
            ? null
            : TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => FractionallySizedBox(
                  widthFactor: v,
                  child: Row(
                    children: [
                      if (soldF > 0)
                        Expanded(
                          flex: soldF,
                          child: Container(color: c.success.solid),
                        ),
                      if (soldF > 0 && balF > 0) const SizedBox(width: 2),
                      if (balF > 0)
                        Expanded(
                          flex: balF,
                          child: Container(color: c.violet.solid),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// KPI TILE
// ---------------------------------------------------------------------------

class _OverviewKpi {
  const _OverviewKpi({
    required this.label,
    required this.value,
    required this.badge,
    required this.icon,
    required this.accent,
    required this.ratio,
    required this.subtext,
    this.unit = ' pcs',
  });

  final String label;
  final int value;
  final String unit;
  final String badge;
  final IconData icon;
  final Accent accent;
  final double ratio;
  final String subtext;
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.kpi});

  final _OverviewKpi kpi;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return AppCard(
      padding: const EdgeInsets.all(18),
      radius: DsRadius.xl - 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: kpi.icon, accent: kpi.accent, size: 38),
              const Spacer(),
              Flexible(
                child: Pill(label: kpi.badge, accent: kpi.accent, dense: true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            kpi.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.caption.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CountUp(
              value: kpi.value,
              suffix: kpi.unit,
              style: t.display.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: c.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Bar(ratio: kpi.ratio, color: kpi.accent.solid, height: 5),
          const SizedBox(height: 10),
          Text(
            kpi.subtext,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.caption.copyWith(fontSize: 11.5, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// STOCK HEALTH (donut)
// ---------------------------------------------------------------------------

class _StockHealthCard extends StatelessWidget {
  const _StockHealthCard({required this.rows});

  final List<BranchStockSummaryRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    int count(StockItemStatus s) => rows.where((r) => r.status == s).length;

    final segments = [
      DonutSegment(
        label: 'Healthy',
        value: count(StockItemStatus.healthy),
        color: c.success.solid,
      ),
      DonutSegment(
        label: 'Low Stock',
        value: count(StockItemStatus.lowStock),
        color: c.warning.solid,
      ),
      DonutSegment(
        label: 'Out of Stock',
        value: count(StockItemStatus.outOfStock),
        color: c.neutral.solid,
      ),
      DonutSegment(
        label: 'Previous Delivery',
        value: count(StockItemStatus.previousDelivery),
        color: c.violet.solid,
      ),
      DonutSegment(
        label: 'Mismatch',
        value: count(StockItemStatus.mismatch),
        color: c.danger.solid,
      ),
    ];

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Stock Health Distribution',
            subtitle: 'Cross-check breakdown across all tracked articles',
            trailing: Pill(
              label: '${rows.length} SKUs',
              accent: c.info,
              dense: true,
            ),
          ),
          const SizedBox(height: 20),
          DonutChart(segments: segments, centerCaption: 'Total SKUs'),
        ],
      ),
    );
  }
}
