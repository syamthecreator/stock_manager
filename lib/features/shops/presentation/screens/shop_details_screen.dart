import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:stock_manager/core/provider/stock_manager_provider.dart';
import 'package:stock_manager/core/theme/app_theme.dart';
import 'package:stock_manager/core/theme/design_tokens.dart';
import 'package:stock_manager/core/widgets/app_buttons.dart';
import 'package:stock_manager/core/widgets/app_common_widgets.dart';
import 'package:stock_manager/core/widgets/app_kpi_grid.dart';
import 'package:stock_manager/features/overview/presentation/widgets/history_lists.dart';
import 'package:stock_manager/features/overview/presentation/widgets/stock_table.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';

import '../controllers/shop_actions_controller.dart';

/// Branch- and shop-level stock balance, invoices, sales reports, and
/// adjustments workspace.
class ShopDetailsScreen extends StatelessWidget {
  const ShopDetailsScreen({
    super.key,
    required this.shop,
    required this.compact,
  });

  final WholesaleShop shop;
  final bool compact;

  // Single vertical rhythm for the whole screen.
  static const double _gap = 10;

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

    final kpis = KpiGrid(
      spacing: _gap,
      items: [
        Kpi(
          label: 'Total Sent',
          value: '${metrics.sent} pcs',
          badge: '${invoices.length} invoices',
          icon: RemixIcons.truck_line,
          accent: c.info,
        ),
        Kpi(
          label: 'Total Sold',
          value: '${metrics.totalSold} pcs',
          badge: '${metrics.sellThroughPercent}% sold',
          icon: RemixIcons.shopping_bag_3_line,
          accent: c.success,
          subtext: metrics.previousDeliverySold > 0
              ? '${metrics.invoicedSold} invoiced • ${metrics.previousDeliverySold} prev. delivery'
              : null,
        ),
        Kpi(
          label: 'Balance Stock',
          value: '${metrics.invoicedBalance} pcs',
          badge: '${metrics.invoicedSkuCount} invoiced SKUs',
          icon: RemixIcons.stack_line,
          accent: c.violet,
          subtext: metrics.previousDeliveryCount > 0
              ? 'Excludes ${metrics.previousDeliveryCount} prev. delivery SKUs'
              : null,
        ),
        Kpi(
          label: 'Needs Attention',
          value: '$alertCount',
          badge: alertCount > 0 ? 'Action needed' : 'Healthy',
          icon: RemixIcons.error_warning_line,
          accent: alertCount > 0 ? c.warning : c.success,
        ),
      ],
    );

    final tabContent = switch (provider.activeTab) {
      0 => StockTable(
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
        const SizedBox(height: _gap),
        kpis,
        if (mismatchCount > 0 && provider.activeTab == 0) ...[
          const SizedBox(height: _gap),
          _PreviousDeliveryBanner(
            mismatchCount: mismatchCount,
            onFilter: () =>
                provider.setStatusFilter(StockItemStatus.previousDelivery),
          ),
        ],
        const SizedBox(height: _gap),
        _WorkspaceToolbar(
          provider: provider,
          summaryCount: summaryRows.length,
          invoicesCount: invoices.length,
          reportsCount: reports.length,
          adjustmentsCount: adjustments.length,
          compact: compact,
        ),
        const SizedBox(height: _gap),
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
          ChoicePill(
            label: 'All Branches',
            selected: selectedBranch == null,
            onTap: () => provider.selectBranch(null),
          ),
          const SizedBox(width: 6),
          for (final b in branches) ...[
            ChoicePill(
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
            const SizedBox(width: 6),
          ],
          SoftButton(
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

/// Slim single-row notice: icon, message, and an inline action. No heavy
/// bordered card; the message can wrap to two lines on narrow screens.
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.warning.soft,
        borderRadius: BorderRadius.circular(DsRadius.md),
        border: Border.all(color: c.warning.line),
      ),
      child: Row(
        children: [
          Icon(RemixIcons.information_line, size: 16, color: c.warning.solid),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$mismatchCount item(s) sold from Previous Delivery or have a '
              'negative balance.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.body.copyWith(fontSize: 12.5, color: c.warning.onSoft),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: onFilter,
            borderRadius: BorderRadius.circular(DsRadius.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                'Filter',
                style: t.button.copyWith(
                  fontSize: 12.5,
                  color: c.warning.onSoft,
                  decoration: TextDecoration.underline,
                  decorationColor: c.warning.onSoft,
                ),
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
    final tabBar = SegmentedTabs(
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

    final search = SearchField(
      hint: 'Search article or item...',
      onChanged: provider.setItemSearch,
    );
    final statusDropdown = _StatusFilterDropdown(provider: provider);

    if (compact) {
      // Narrow screens: tabs on top, search + filter on the row below.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          tabBar,
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 8),
              statusDropdown,
            ],
          ),
        ],
      );
    }

    // Wide screens: tabs fill the left, search + filter pinned to the right end.
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: tabBar,
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 220, child: search),
        const SizedBox(width: 8),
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
