import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:wholesale_stock/core/theme/ds_colors.dart';
import 'package:wholesale_stock/core/theme/ds_theme.dart';
import 'package:wholesale_stock/core/theme/ds_tokens.dart';
import 'package:wholesale_stock/core/widgets/ds_animations.dart';
import 'package:wholesale_stock/core/widgets/ds_buttons.dart';
import 'package:wholesale_stock/core/widgets/ds_components.dart';
import 'package:wholesale_stock/core/provider/wholesale_stock_provider.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';

import '../widgets/ws_shop_card.dart';

/// Dedicated showcase screen for all created wholesale partner shops.
/// Tapping any shop card opens that shop's branch & stock workspace.
class WholesaleShopsScreen extends StatelessWidget {
  const WholesaleShopsScreen({super.key, required this.onAddShop});

  final VoidCallback onAddShop;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final provider = context.watch<WholesaleStockProvider>();
    final shops = provider.filteredShops;

    final summary = provider.computeGlobalSummary();
    final alertCount = summary
        .where((r) => r.status != StockItemStatus.healthy)
        .length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WsReveal(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 700;

                final heading = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                );
                final search = DsSearchField(
                  hint: 'Filter shops...',
                  onChanged: provider.setShopSearch,
                );

                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [heading, const SizedBox(height: 12), search],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: heading),
                    SizedBox(width: 260, child: search),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          if (provider.shops.isNotEmpty) ...[
            LayoutBuilder(
              builder: (context, box) {
                const spacing = 14.0;
                final w = box.maxWidth;
                final cols = w >= 560 ? 3 : 1;
                final itemW = (w - spacing * (cols - 1)) / cols;
                final stats = <_Stat>[
                  _Stat(
                    'Partners',
                    provider.shops.length,
                    RemixIcons.store_2_line,
                    c.info,
                  ),
                  _Stat(
                    'Tracked Branches',
                    provider.branches.length,
                    RemixIcons.map_pin_2_line,
                    c.violet,
                  ),
                  _Stat(
                    'Needs Attention',
                    alertCount,
                    RemixIcons.error_warning_line,
                    alertCount > 0 ? c.warning : c.success,
                  ),
                ];
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (var i = 0; i < stats.length; i++)
                      SizedBox(
                        width: itemW,
                        child: WsReveal(
                          delay: 80 + i * 70,
                          child: _StatTile(stat: stats[i]),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
          ],
          if (provider.shops.isEmpty)
            WsReveal(
              delay: 100,
              child: DsCard(
                padding: EdgeInsets.zero,
                child: DsEmptyState(
                  icon: RemixIcons.store_2_line,
                  accent: c.info,
                  title: 'No wholesale shops yet',
                  message: 'Add a wholesale partner (for example: Lulu, BestMart) to showcase it here and track branches, invoices, and sales.',
                  actions: [
                    DsPrimaryButton(
                      label: 'Add First Shop',
                      icon: RemixIcons.add_line,
                      onPressed: onAddShop,
                    ),
                  ],
                ),
              ),
            )
          else if (shops.isEmpty)
            DsCard(
              padding: EdgeInsets.zero,
              child: DsEmptyState(
                icon: RemixIcons.search_line,
                accent: c.neutral,
                title: 'No matching shops',
                message: 'Try a different name in the filter above.',
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 400,
                mainAxisExtent: 236,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: shops.length,
              itemBuilder: (context, index) => WsReveal(
                key: ValueKey(shops[index].id),
                delay: 240 + (index.clamp(0, 8)) * 70,
                child: WsShopCard(shop: shops[index]),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _Stat {
  const _Stat(this.label, this.value, this.icon, this.accent);

  final String label;
  final int value;
  final IconData icon;
  final DsAccent accent;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return DsCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      radius: DsRadius.xl - 2,
      child: Row(
        children: [
          DsIconTile(icon: stat.icon, accent: stat.accent, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: 2),
                WsCountUp(
                  value: stat.value,
                  style: t.display.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
