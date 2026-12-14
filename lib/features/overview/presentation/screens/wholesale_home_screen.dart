import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:wholesale_stock/core/provider/theme_provider.dart';
import 'package:wholesale_stock/core/provider/wholesale_stock_provider.dart';
import 'package:wholesale_stock/core/theme/ds_theme.dart';
import 'package:wholesale_stock/core/widgets/ds_buttons.dart';
import 'package:wholesale_stock/core/widgets/ws_app_shell.dart';
import 'package:wholesale_stock/core/widgets/ws_sidebar.dart';
import 'package:wholesale_stock/features/overview/presentation/widgets/ws_overview_dashboard.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';
import 'package:wholesale_stock/features/wholesale_shops/presentation/controllers/shop_actions_controller.dart';
import 'package:wholesale_stock/features/wholesale_shops/presentation/screens/wholesale_shop_workspace.dart';
import 'package:wholesale_stock/features/wholesale_shops/presentation/screens/wholesale_shops_screen.dart';

/// Root application screen wiring [WsAppShell] with Overview, Wholesale Shops,
/// and Shop/Branch workspace views.
class WholesaleHomeScreen extends StatelessWidget {
  const WholesaleHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DsThemeScope(
      child: Builder(builder: (context) => _buildShell(context)),
    );
  }

  Widget _buildShell(BuildContext context) {
    final provider = context.watch<WholesaleStockProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final selectedShop = provider.selectedShop;
    final selectedBranch = provider.selectedBranch;
    final sidebarWidth = provider.sidebarCollapsed ? 72.0 : 256.0;

    return WsAppShell(
      sidebarWidth: sidebarWidth,
      loading: provider.loading && provider.shops.isEmpty,
      bodyKey: ValueKey(selectedShop?.id ?? '__${provider.section.name}__'),
      sidebar: WsSidebar(
        collapsed: provider.sidebarCollapsed,
        onToggleCollapse: provider.toggleSidebarCollapsed,
        onAddShop: () => ShopActionsController.addShop(context, provider),
      ),
      drawerBuilder: (drawerContext) => WsSidebar(
        width: 288,
        showBorder: false,
        onNavigated: () => Navigator.of(drawerContext).pop(),
        onAddShop: () {
          Navigator.of(drawerContext).pop();
          ShopActionsController.addShop(context, provider);
        },
      ),
      topBarBuilder: (ctx, {required hasSidebar, required compact, required contentWidth}) {
        final isShopsSection =
            selectedShop == null &&
            provider.section == WorkspaceSection.wholesaleShops;

        final actions = _buildHeaderActions(
          context,
          provider,
          selectedShop,
          selectedBranch,
          isShopsSection: isShopsSection,
        );

        final title = selectedShop == null
            ? (isShopsSection ? 'Wholesale Shops' : 'Wholesale Stock Overview')
            : (selectedBranch == null
                  ? '${selectedShop.name} — All Branches'
                  : '${selectedShop.name} / ${selectedBranch.name}');

        final subtitle = selectedShop == null
            ? (isShopsSection
                  ? '${provider.shops.length} wholesale partner(s) • Tap any shop card to view branches and stock'
                  : 'Monitor stock sent (PDF) vs. shop sales (CSV / XLSX) across all partners')
            : (selectedBranch != null && selectedBranch.siteCodes.isNotEmpty
                  ? 'Site Code(s): ${selectedBranch.siteCodes.join(', ')}  •  Low stock limit: ${selectedBranch.lowStockThreshold} pcs'
                  : '${provider.branchesForShop(selectedShop.id).length} branch(es) tracked');

        final inlineActions = selectedShop == null
            ? contentWidth >= 560
            : contentWidth >= 1120;

        return WsTopAppBar(
          breadcrumbs: _buildBreadcrumbs(provider, selectedShop, selectedBranch),
          title: title,
          subtitle: subtitle,
          actions: actions,
          hasSidebar: hasSidebar,
          compact: compact,
          inlineActions: inlineActions,
          busy: provider.busy,
          showMobileThemeToggle: selectedShop == null,
          isDark: themeProvider.isDark,
          onToggleTheme: themeProvider.toggleTheme,
        );
      },
      body: Builder(
        builder: (ctx) {
          final width = MediaQuery.sizeOf(ctx).width;
          final compact = width < 720;
          if (selectedShop != null) {
            return WholesaleShopWorkspace(
              shop: selectedShop,
              compact: compact,
            );
          }
          if (provider.section == WorkspaceSection.wholesaleShops) {
            return WholesaleShopsScreen(
              onAddShop: () => ShopActionsController.addShop(ctx, provider),
            );
          }
          return const WsOverviewDashboard();
        },
      ),
    );
  }

  List<Widget> _buildHeaderActions(
    BuildContext context,
    WholesaleStockProvider provider,
    WholesaleShop? selectedShop,
    WholesaleBranch? selectedBranch, {
    required bool isShopsSection,
  }) {
    if (selectedShop == null) {
      return [
        DsSoftButton(
          label: provider.last30DaysOnly ? 'Last 30 Days' : 'All Time',
          icon: RemixIcons.calendar_line,
          onPressed: provider.toggleDateRangeFilter,
        ),
        if (!isShopsSection)
          DsSoftButton(
            label: 'Upload Invoice / Sales',
            icon: RemixIcons.upload_cloud_2_line,
            onPressed: () {
              if (provider.shops.isEmpty) {
                ShopActionsController.addShop(context, provider);
              } else {
                provider.selectShop(provider.shops.first.id);
              }
            },
          ),
        DsPrimaryButton(
          label: 'Add Shop',
          icon: RemixIcons.add_line,
          onPressed: () => ShopActionsController.addShop(context, provider),
        ),
      ];
    }

    final summaryRows = selectedBranch == null
        ? provider.computeShopSummary(selectedShop.id)
        : provider.computeBranchSummary(selectedBranch.id);

    return [
      DsSoftButton(
        label: 'Upload Invoice',
        icon: RemixIcons.file_pdf_2_line,
        onPressed: provider.busy
            ? null
            : () => ShopActionsController.uploadInvoicePdf(
                context,
                provider,
                selectedShop,
                selectedBranch,
              ),
      ),
      DsPrimaryButton(
        label: 'Upload Sales Report',
        icon: RemixIcons.file_excel_2_line,
        disabled: provider.busy,
        onPressed: () => ShopActionsController.uploadSalesFile(
          context,
          provider,
          selectedShop,
          selectedBranch,
        ),
      ),
      DsSoftButton(
        label: 'Export CSV',
        icon: RemixIcons.download_2_line,
        onPressed: summaryRows.isEmpty
            ? null
            : () => ShopActionsController.exportSummaryCsv(
                selectedShop.name,
                selectedBranch?.name ?? 'All_Branches',
                summaryRows,
              ),
      ),
    ];
  }

  List<WsBreadcrumbItem> _buildBreadcrumbs(
    WholesaleStockProvider provider,
    WholesaleShop? selectedShop,
    WholesaleBranch? selectedBranch,
  ) {
    if (selectedShop == null) {
      final isShops = provider.section == WorkspaceSection.wholesaleShops;
      return [
        const WsBreadcrumbItem('Workspace'),
        WsBreadcrumbItem(isShops ? 'Wholesale Shops' : 'Overview', active: true),
      ];
    }

    final rootLabel = provider.section == WorkspaceSection.wholesaleShops
        ? 'Wholesale Shops'
        : 'Overview';

    return [
      WsBreadcrumbItem(rootLabel, onTap: () => provider.selectShop(null)),
      WsBreadcrumbItem(
        selectedShop.name,
        active: selectedBranch == null,
        onTap: selectedBranch == null ? null : () => provider.selectBranch(null),
      ),
      if (selectedBranch != null)
        WsBreadcrumbItem(selectedBranch.name, active: true),
    ];
  }
}
