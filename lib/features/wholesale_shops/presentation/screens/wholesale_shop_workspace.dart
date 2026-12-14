import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:wholesale_stock/core/provider/wholesale_stock_provider.dart';
import 'package:wholesale_stock/core/theme/ds_theme.dart';
import 'package:wholesale_stock/core/theme/ds_tokens.dart';
import 'package:wholesale_stock/core/widgets/ds_buttons.dart';
import 'package:wholesale_stock/core/widgets/ds_components.dart';
import 'package:wholesale_stock/core/widgets/ws_kpi_grid.dart';
import 'package:wholesale_stock/features/overview/presentation/widgets/ws_history_lists.dart';
import 'package:wholesale_stock/features/overview/presentation/widgets/ws_stock_table.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';

import '../controllers/shop_actions_controller.dart';

/// Branch- and shop-level stock balance, invoices, sales reports, and
/// adjustments workspace.
class WholesaleShopWorkspace extends StatelessWidget {
  const WholesaleShopWorkspace({
    super.key,
    required this.shop,
    required this.compact,
  });

  final WholesaleShop shop;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final provider = context.watch<WholesaleStockProvider>();
    final branches = provider.branchesForShop(shop.id);
    final selectedBranch = provider.selectedBranch;

    final summaryRows = selectedBranch == null
        ? provider.computeShopSummary(shop.id)
        : provider.computeBranchSummary(selectedBranch.id);
    final filteredRows = provider.filterAndSortRows(summaryRows);

    final invoices = selectedBranch == null
        ? provider.invoicesForShop(shop.id)
        : provider.invoicesForBranch(selectedBranch.id);
    final reports = selectedBranch == null
        ? provider.reportsForShop(shop.id)
        : provider.reportsForBranch(selectedBranch.id);
    final adjustments = selectedBranch == null
        ? provider.adjustmentsForShop(shop.id)
        : provider.adjustmentsForBranch(selectedBranch.id);

    final metrics = StockMetrics.fromRows(summaryRows);
    final alertCount = summaryRows
        .where((r) => r.status != StockItemStatus.healthy)
        .length;
    final mismatchCount = summaryRows
        .where(
          (r) =>
              r.status == StockItemStatus.mismatch ||
              r.status == StockItemStatus.previousDelivery,
        )
        .length;

    final kpis = WsKpiGrid(
      spacing: 12,
      items: [
        WsKpi(
          label: 'Total Sent',
          value: '${metrics.sent} pcs',
          badge: '${invoices.length} invoices',
          icon: RemixIcons.truck_line,
          accent: c.info,
        ),
        WsKpi(
          label: 'Total Sold',
          value: '${metrics.totalSold} pcs',
          badge: '${metrics.sellThroughPercent}% sold',
          icon: RemixIcons.shopping_bag_3_line,
          accent: c.success,
          subtext: metrics.previousDeliverySold > 0
              ? '${metrics.invoicedSold} invoiced • ${metrics.previousDeliverySold} prev. delivery'
              : null,
        ),
        WsKpi(
          label: 'Balance Stock',
          value: '${metrics.invoicedBalance} pcs',
          badge: '${metrics.invoicedSkuCount} invoiced SKUs',
          icon: RemixIcons.stack_line,
          accent: c.violet,
          subtext: metrics.previousDeliveryCount > 0
              ? 'Excludes ${metrics.previousDeliveryCount} prev. delivery SKUs'
              : null,
        ),
        WsKpi(
          label: 'Needs Attention',
          value: '$alertCount',
          badge: alertCount > 0 ? 'Action needed' : 'Healthy',
          icon: RemixIcons.error_warning_line,
          accent: alertCount > 0 ? c.warning : c.success,
        ),
      ],
    );

    final tabContent = switch (provider.activeTab) {
      0 => WsStockTable(
        selectedBranch: selectedBranch,
        rows: filteredRows,
        onAdjust: (row) {
          if (selectedBranch == null) return;
          ShopActionsController.adjustRow(
            context,
            provider,
            shop.id,
            selectedBranch.id,
            row,
          );
        },
      ),
      1 => WsInvoicesList(
        invoices: invoices,
        branches: branches,
        provider: provider,
      ),
      2 => WsReportsList(
        reports: reports,
        branches: branches,
        provider: provider,
      ),
      _ => WsAdjustmentsList(
        adjustments: adjustments,
        branches: branches,
        provider: provider,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BranchFilterStrip(
          shopId: shop.id,
          branches: branches,
          selectedBranch: selectedBranch,
          provider: provider,
        ),
        const SizedBox(height: 16),
        kpis,
        if (mismatchCount > 0 && provider.activeTab == 0) ...[
          const SizedBox(height: 14),
          _PreviousDeliveryBanner(
            mismatchCount: mismatchCount,
            onFilter: () =>
                provider.setStatusFilter(StockItemStatus.previousDelivery),
          ),
        ],
        const SizedBox(height: 14),
        _WorkspaceToolbar(
          provider: provider,
          summaryCount: summaryRows.length,
          invoicesCount: invoices.length,
          reportsCount: reports.length,
          adjustmentsCount: adjustments.length,
          compact: compact,
        ),
        const SizedBox(height: 14),
        Expanded(child: tabContent),
      ],
    );
  }
}

class _BranchFilterStrip extends StatelessWidget {
  const _BranchFilterStrip({
    required this.shopId,
    required this.branches,
    required this.selectedBranch,
    required this.provider,
  });

  final String shopId;
  final List<WholesaleBranch> branches;
  final WholesaleBranch? selectedBranch;
  final WholesaleStockProvider provider;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          DsChoicePill(
            label: 'All Branches',
            selected: selectedBranch == null,
            onTap: () => provider.selectBranch(null),
          ),
          const SizedBox(width: 8),
          for (final b in branches) ...[
            DsChoicePill(
              label: b.siteCodes.isEmpty
                  ? b.name
                  : '${b.name} (${b.siteCodes.join(', ')})',
              selected: selectedBranch?.id == b.id,
              onTap: () => provider.selectBranch(b.id),
              onEdit: selectedBranch?.id == b.id
                  ? () => ShopActionsController.editBranch(context, provider, b)
                  : null,
              onDelete: selectedBranch?.id == b.id
                  ? () =>
                        ShopActionsController.deleteBranch(context, provider, b)
                  : null,
            ),
            const SizedBox(width: 8),
          ],
          DsSoftButton(
            label: 'Add Branch',
            icon: RemixIcons.add_line,
            compact: true,
            onPressed: () =>
                ShopActionsController.addBranch(context, provider, shopId),
          ),
        ],
      ),
    );
  }
}

class _PreviousDeliveryBanner extends StatelessWidget {
  const _PreviousDeliveryBanner({
    required this.mismatchCount,
    required this.onFilter,
  });

  final int mismatchCount;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.warning.soft,
        borderRadius: BorderRadius.circular(DsRadius.lg),
        border: Border.all(color: c.warning.line),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                RemixIcons.information_line,
                size: 18,
                color: c.warning.solid,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  '$mismatchCount item(s) sold from Previous Delivery or have a negative balance. Upload missing older PDFs or adjust stock.',
                  style: t.body.copyWith(
                    fontSize: 13,
                    color: c.warning.onSoft,
                  ),
                ),
              ),
            ],
          ),
          InkWell(
            onTap: onFilter,
            borderRadius: BorderRadius.circular(DsRadius.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                'Filter Previous Delivery',
                style: t.button.copyWith(color: c.warning.onSoft),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceToolbar extends StatelessWidget {
  const _WorkspaceToolbar({
    required this.provider,
    required this.summaryCount,
    required this.invoicesCount,
    required this.reportsCount,
    required this.adjustmentsCount,
    required this.compact,
  });

  final WholesaleStockProvider provider;
  final int summaryCount;
  final int invoicesCount;
  final int reportsCount;
  final int adjustmentsCount;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tabBar = DsSegmentedTabs(
      selected: provider.activeTab,
      onChanged: provider.setActiveTab,
      labels: [
        'Stock Balance ($summaryCount)',
        'Invoices ($invoicesCount)',
        'Sales Reports ($reportsCount)',
        'Adjustments ($adjustmentsCount)',
      ],
    );

    if (provider.activeTab != 0) return tabBar;

    final search = DsSearchField(
      hint: 'Search article or item...',
      onChanged: provider.setItemSearch,
    );
    final statusDropdown = _StatusFilterDropdown(provider: provider);

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          tabBar,
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 10),
              statusDropdown,
            ],
          ),
        ],
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        tabBar,
        SizedBox(width: 220, child: search),
        statusDropdown,
      ],
    );
  }
}

class _StatusFilterDropdown extends StatelessWidget {
  const _StatusFilterDropdown({required this.provider});

  final WholesaleStockProvider provider;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(DsRadius.md),
        border: Border.all(color: c.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<StockItemStatus?>(
          value: provider.statusFilter,
          dropdownColor: c.surface,
          borderRadius: BorderRadius.circular(DsRadius.lg),
          icon: Icon(
            RemixIcons.arrow_down_s_line,
            size: 18,
            color: c.textMuted,
          ),
          style: t.body.copyWith(fontSize: 13),
          hint: Text('All Status', style: t.bodyMuted),
          items: const [
            DropdownMenuItem(value: null, child: Text('All Status')),
            DropdownMenuItem(
              value: StockItemStatus.previousDelivery,
              child: Text('Previous Delivery'),
            ),
            DropdownMenuItem(
              value: StockItemStatus.mismatch,
              child: Text('Mismatch'),
            ),
            DropdownMenuItem(
              value: StockItemStatus.lowStock,
              child: Text('Low Stock'),
            ),
            DropdownMenuItem(
              value: StockItemStatus.outOfStock,
              child: Text('Out of Stock'),
            ),
            DropdownMenuItem(
              value: StockItemStatus.healthy,
              child: Text('Healthy'),
            ),
          ],
          onChanged: provider.setStatusFilter,
        ),
      ),
    );
  }
}
