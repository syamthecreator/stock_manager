import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:wholesale_stock/core/theme/ds_colors.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';
import 'package:wholesale_stock/core/provider/wholesale_stock_provider.dart';

import 'package:wholesale_stock/core/theme/ds_theme.dart';
import 'package:wholesale_stock/core/theme/ds_tokens.dart';
import 'package:wholesale_stock/core/widgets/ds_animations.dart';
import 'package:wholesale_stock/core/widgets/ds_buttons.dart';
import 'package:wholesale_stock/core/widgets/ds_charts.dart';
import 'package:wholesale_stock/core/widgets/ds_components.dart';
import 'package:wholesale_stock/features/wholesale_shops/presentation/widgets/ws_dialogs.dart';
import 'package:wholesale_stock/features/wholesale_shops/presentation/widgets/ws_status.dart';

/// Premium animated overview: hero summary, KPI tiles, charts,
/// partner shop cards and an attention queue.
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
    final filteredShops = provider.filteredShops;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackCharts = constraints.maxWidth < 900;
        final healthCard = _StockHealthCard(rows: globalSummary);
        final velocityCard = _ShopVelocityCard(provider: provider);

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
            WsReveal(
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
                        child: WsReveal(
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
              WsReveal(delay: 380, child: healthCard),
              const SizedBox(height: 16),
              WsReveal(delay: 450, child: velocityCard),
            ] else
              WsReveal(
                delay: 380,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: healthCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 6, child: velocityCard),
                  ],
                ),
              ),
            const SizedBox(height: 22),
            if (provider.shops.isEmpty)
              WsReveal(
                delay: 500,
                child: DsCard(
                  padding: EdgeInsets.zero,
                  child: DsEmptyState(
                    icon: RemixIcons.store_2_line,
                    accent: c.info,
                    title: 'No Wholesale Shops Yet',
                    message: 'Add Lulu or Pothys to start uploading Tax Invoices (PDF) and Shop Sales Reports (CSV / XLSX).',
                    actions: [
                      DsSoftButton(
                        label: 'Quick Add: Lulu',
                        icon: RemixIcons.add_line,
                        onPressed: () => provider.addShop('Lulu'),
                      ),
                      DsSoftButton(
                        label: 'Quick Add: Pothys',
                        icon: RemixIcons.add_line,
                        onPressed: () => provider.addShop('Pothys'),
                      ),
                      DsPrimaryButton(
                        label: 'Custom Partner',
                        icon: RemixIcons.store_2_line,
                        onPressed: () async {
                          final name = await showShopFormDialog(context);
                          if (name != null && context.mounted) {
                            await provider.addShop(name);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              )
            else if (filteredShops.isEmpty)
              DsCard(
                padding: EdgeInsets.zero,
                child: DsEmptyState(
                  icon: RemixIcons.search_line,
                  accent: c.neutral,
                  title: 'No matching shops',
                  message: 'Try a different name in the filter above.',
                ),
              )
            else ...[
              WsReveal(
                delay: 500,
                child: DsSectionHeader(
                  title: 'Wholesale Partners',
                  subtitle: 'Tap a partner to open branches and stock',
                  trailing: DsPill(
                    label: '${filteredShops.length} shops',
                    accent: c.info,
                    dense: true,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, box) {
                  const spacing = 14.0;
                  final w = box.maxWidth;
                  final cols = w >= 1100 ? 3 : (w >= 640 ? 2 : 1);
                  final itemW = (w - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (var i = 0; i < filteredShops.length; i++)
                        SizedBox(
                          width: itemW,
                          child: WsReveal(
                            delay: 560 + (i.clamp(0, 6)) * 70,
                            child: _ShopCard(
                              provider: provider,
                              shop: filteredShops[i],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
            if (provider.shops.isNotEmpty) ...[
              const SizedBox(height: 22),
              WsReveal(delay: 700, child: _AttentionCard(rows: attention)),
            ],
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
            DsPill(
              label: 'Live overview',
              accent: c.success,
              dot: true,
              dense: true,
            ),
            DsPill(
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
            WsCountUp(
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
            DsLegendDot(label: 'Sold  $sold', color: c.success.solid),
            DsLegendDot(label: 'Remaining  $balance', color: c.violet.solid),
            DsLegendDot(label: 'Dispatched  $sent', color: c.info.solid),
          ],
        ),
      ],
    );

    final ring = DsRing(
      value: ratio,
      color: c.primary,
      size: 112,
      stroke: 11,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WsCountUp(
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

    return DsCard(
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
  final DsAccent accent;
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
    return DsCard(
      padding: const EdgeInsets.all(18),
      radius: DsRadius.xl - 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DsIconTile(icon: kpi.icon, accent: kpi.accent, size: 38),
              const Spacer(),
              Flexible(
                child: DsPill(
                  label: kpi.badge,
                  accent: kpi.accent,
                  dense: true,
                ),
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
            child: WsCountUp(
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
          DsBar(ratio: kpi.ratio, color: kpi.accent.solid, height: 5),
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
// SHOP CARD
// ---------------------------------------------------------------------------

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.provider, required this.shop});

  final WholesaleStockProvider provider;
  final WholesaleShop shop;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final rows = provider.computeShopSummary(shop.id);
    final m = StockMetrics.fromRows(rows);
    final sent = m.sent;
    final sold = m.totalSold;
    final bal = m.invoicedBalance;
    final alerts = rows
        .where((r) => r.status != StockItemStatus.healthy)
        .length;
    final pct = m.sellThroughRatio;
    final branches = provider.branchesForShop(shop.id).length;

    Widget stat(String label, int v, Color color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.caption.copyWith(fontSize: 11)),
          const SizedBox(height: 2),
          WsCountUp(
            value: v,
            style: t.numberStrong.copyWith(fontSize: 16, color: color),
          ),
        ],
      ),
    );

    return DsCard(
      onTap: () => provider.selectShop(shop.id),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DsIconTile(
                icon: RemixIcons.store_2_line,
                accent: c.info,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.body.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('$branches branch(es)', style: t.caption),
                  ],
                ),
              ),
              Icon(
                RemixIcons.arrow_right_up_line,
                size: 18,
                color: c.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              stat('Sent', sent, c.textPrimary),
              stat('Sold', sold, c.success.onSoft),
              stat('Balance', bal, bal < 0 ? c.danger.solid : c.violet.solid),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DsBar(ratio: pct, color: c.success.solid, height: 6),
              ),
              const SizedBox(width: 10),
              Text(
                '${(pct * 100).round()}%',
                style: t.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DsPill(
            label: alerts > 0 ? '$alerts need attention' : 'All healthy',
            accent: alerts > 0 ? c.warning : c.success,
            dot: true,
            dense: true,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ATTENTION QUEUE
// ---------------------------------------------------------------------------

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({required this.rows});

  final List<BranchStockSummaryRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final shown = rows.take(6).toList();

    return DsCard(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: DsSectionHeader(
              title: 'Needs Attention',
              subtitle: 'Low stock, mismatches and previous-delivery sales',
              trailing: DsPill(
                label: rows.isEmpty ? 'All clear' : '${rows.length} items',
                accent: rows.isEmpty ? c.success : c.warning,
                dense: true,
              ),
            ),
          ),
          Divider(height: 1, color: c.divider),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      RemixIcons.checkbox_circle_line,
                      color: c.success.solid,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text('Everything looks healthy.', style: t.bodyMuted),
                  ],
                ),
              ),
            )
          else
            for (var i = 0; i < shown.length; i++) ...[
              if (i > 0) Divider(height: 1, color: c.divider),
              DsHoverRow(
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        shown[i].articleCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.body.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Text(
                        shown[i].description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.body.copyWith(color: c.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${shown[i].balanceQty} pcs',
                      style: t.numberStrong.copyWith(
                        color: shown[i].balanceQty < 0
                            ? c.danger.solid
                            : c.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    WsStatusPill(status: shown[i].status),
                  ],
                ),
              ),
            ],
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
      DsDonutSegment(
        label: 'Healthy',
        value: count(StockItemStatus.healthy),
        color: c.success.solid,
      ),
      DsDonutSegment(
        label: 'Low Stock',
        value: count(StockItemStatus.lowStock),
        color: c.warning.solid,
      ),
      DsDonutSegment(
        label: 'Out of Stock',
        value: count(StockItemStatus.outOfStock),
        color: c.neutral.solid,
      ),
      DsDonutSegment(
        label: 'Previous Delivery',
        value: count(StockItemStatus.previousDelivery),
        color: c.violet.solid,
      ),
      DsDonutSegment(
        label: 'Mismatch',
        value: count(StockItemStatus.mismatch),
        color: c.danger.solid,
      ),
    ];

    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DsSectionHeader(
            title: 'Stock Health Distribution',
            subtitle: 'Cross-check breakdown across all tracked articles',
            trailing: DsPill(
              label: '${rows.length} SKUs',
              accent: c.info,
              dense: true,
            ),
          ),
          const SizedBox(height: 20),
          DsDonutChart(segments: segments, centerCaption: 'Total SKUs'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PARTNER VELOCITY (bars + ring)
// ---------------------------------------------------------------------------

class _ShopVelocityCard extends StatelessWidget {
  const _ShopVelocityCard({required this.provider});

  final WholesaleStockProvider provider;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final shops = provider.shops;

    var maxQty = 1;
    var totalSent = 0;
    var totalSold = 0;
    final rowsData = <(String, int, int)>[];
    for (final s in shops) {
      final sum = provider.computeShopSummary(s.id);
      final m = StockMetrics.fromRows(sum);
      final sent = m.sent;
      final sold = m.invoicedSold;
      totalSent += sent;
      totalSold += sold;
      if (sent > maxQty) maxQty = sent;
      if (sold > maxQty) maxQty = sold;
      rowsData.add((s.name, sent, sold));
    }
    final ratio = totalSent > 0 ? totalSold / totalSent : 0.0;

    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DsSectionHeader(
            title: 'Partner Stock Velocity',
            subtitle: 'Dispatched vs. sold quantities per wholesale shop',
            trailing: Wrap(
              spacing: 12,
              children: [
                DsLegendDot(label: 'Sent', color: c.info.solid),
                DsLegendDot(label: 'Sold', color: c.success.solid),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (shops.isEmpty)
            Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: 0.22,
                  child: Column(
                    children: [
                      for (final sample in const [
                        ('Lulu Hypermarket', 0.85, 0.62),
                        ('Pothys Retail', 0.68, 0.45),
                        ('Partner Store', 0.48, 0.30),
                      ]) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 110,
                              height: 10,
                              decoration: BoxDecoration(
                                color: c.surfaceAlt,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Container(
                              width: 54,
                              height: 10,
                              decoration: BoxDecoration(
                                color: c.surfaceAlt,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        DsBar(ratio: sample.$2, color: c.info.solid, height: 6),
                        const SizedBox(height: 4),
                        DsBar(
                          ratio: sample.$3,
                          color: c.success.solid,
                          height: 6,
                        ),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.border),
                  ),
                  child: Text(
                    'Add a wholesale shop to compare Sent vs. Sold velocity',
                    textAlign: TextAlign.center,
                    style: t.bodyMuted,
                  ),
                ),
              ],
            )
          else ...[
            Row(
              children: [
                DsRing(
                  value: ratio,
                  color: c.success.solid,
                  size: 84,
                  child: Text(
                    '${(ratio * 100).round()}%',
                    style: t.heading.copyWith(fontSize: 17),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Overall sell-through', style: t.subheading),
                      const SizedBox(height: 3),
                      Text(
                        '$totalSold of $totalSent pcs sold across all partners',
                        style: t.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(height: 1, color: c.divider),
            const SizedBox(height: 18),
            for (var i = 0; i < rowsData.take(4).length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              DsDualBarRow(
                label: rowsData[i].$1,
                firstValue: rowsData[i].$2,
                secondValue: rowsData[i].$3,
                maxValue: maxQty,
                firstColor: c.info.solid,
                secondColor: c.success.solid,
                firstName: 'Sent',
                secondName: 'Sold',
              ),
            ],
          ],
        ],
      ),
    );
  }
}
