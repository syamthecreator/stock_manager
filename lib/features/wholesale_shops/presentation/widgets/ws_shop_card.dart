import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:wholesale_stock/core/theme/ds_theme.dart';
import 'package:wholesale_stock/core/widgets/ds_animations.dart';
import 'package:wholesale_stock/core/widgets/ds_charts.dart';
import 'package:wholesale_stock/core/widgets/ds_components.dart';
import 'package:wholesale_stock/core/widgets/ds_dialog.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';
import 'package:wholesale_stock/core/provider/wholesale_stock_provider.dart';

import 'ws_dialogs.dart';

/// Partner card displaying branch count, stock alerts, sell-through ring,
/// and sent/sold/balance totals. Tapping opens the shop's detail workspace.
class WsShopCard extends StatelessWidget {
  const WsShopCard({super.key, required this.shop});

  final WholesaleShop shop;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final provider = context.read<WholesaleStockProvider>();

    final branches = provider.branchesForShop(shop.id);
    final summary = provider.computeShopSummary(shop.id);
    final metrics = StockMetrics.fromRows(summary);
    final totalSent = metrics.sent;
    final totalSold = metrics.totalSold;
    final totalBal = metrics.invoicedBalance;
    final alerts = summary
        .where((r) => r.status != StockItemStatus.healthy)
        .length;
    final ratio = metrics.sellThroughRatio;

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
                size: 44,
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
                      style: t.heading.copyWith(fontSize: 16.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${branches.length} ${branches.length == 1 ? 'Branch' : 'Branches'}',
                      style: t.caption,
                    ),
                  ],
                ),
              ),
              _ShopMenu(shop: shop),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              DsRing(
                value: ratio,
                color: c.success.solid,
                size: 66,
                stroke: 7,
                child: WsCountUp(
                  value: (ratio * 100).round(),
                  suffix: '%',
                  style: t.heading.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _MiniMetric(label: 'Sent', value: totalSent),
                    ),
                    Expanded(
                      child: _MiniMetric(label: 'Sold', value: totalSold),
                    ),
                    Expanded(
                      child: _MiniMetric(
                        label: 'Balance',
                        value: totalBal,
                        danger: totalBal < 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: c.divider),
          const SizedBox(height: 12),
          Row(
            children: [
              DsPill(
                label: alerts > 0 ? '$alerts alerts' : 'All healthy',
                accent: alerts > 0 ? c.warning : c.success,
                dot: alerts == 0,
                icon: alerts > 0 ? RemixIcons.error_warning_line : null,
                dense: true,
              ),
              const Spacer(),
              Text(
                'View workspace',
                style: t.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                ),
              ),
              const SizedBox(width: 4),
              Icon(RemixIcons.arrow_right_line, size: 14, color: c.primary),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShopMenu extends StatelessWidget {
  const _ShopMenu({required this.shop});

  final WholesaleShop shop;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final provider = context.read<WholesaleStockProvider>();
    return PopupMenuButton<String>(
      tooltip: 'Shop options',
      padding: EdgeInsets.zero,
      icon: Icon(RemixIcons.more_2_fill, size: 18, color: c.textMuted),
      onSelected: (action) async {
        if (action == 'edit') {
          final newName = await showShopFormDialog(context, existing: shop);
          if (newName != null && context.mounted) {
            await provider.updateShop(shop.id, newName);
          }
        } else if (action == 'delete') {
          final ok = await showDsConfirmDialog(
            context,
            title: 'Delete Shop',
            message:
                'Delete "${shop.name}" and all its branches, invoices, and sales reports?',
          );
          if (ok && context.mounted) {
            await provider.deleteShop(shop.id);
          }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(RemixIcons.edit_line, size: 16, color: c.textSecondary),
              const SizedBox(width: 10),
              Text('Rename Shop', style: t.body),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(RemixIcons.delete_bin_line, size: 16, color: c.danger.solid),
              const SizedBox(width: 10),
              Text(
                'Delete Shop',
                style: t.body.copyWith(color: c.danger.solid),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    this.danger = false,
  });

  final String label;
  final int value;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.caption.copyWith(fontSize: 11.5)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: WsCountUp(
            value: value,
            style: t.numberStrong.copyWith(
              fontSize: 16,
              color: danger ? c.danger.solid : c.textPrimary,
            ),
          ),
        ),
        Text('pcs', style: t.caption.copyWith(fontSize: 10.5)),
      ],
    );
  }
}
