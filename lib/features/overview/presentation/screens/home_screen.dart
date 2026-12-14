import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:stock_manager/core/provider/stock_manager_provider.dart';
import 'package:stock_manager/core/provider/theme_provider.dart';
import 'package:stock_manager/core/theme/app_theme.dart';
import 'package:stock_manager/core/widgets/app_buttons.dart';
import 'package:stock_manager/core/widgets/app_shell.dart';
import 'package:stock_manager/core/widgets/app_sidebar.dart';
import 'package:stock_manager/features/overview/presentation/widgets/overview_dashboard.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';
import 'package:stock_manager/features/shops/presentation/controllers/shop_actions_controller.dart';
import 'package:stock_manager/features/shops/presentation/screens/shop_details_screen.dart';
import 'package:stock_manager/features/shops/presentation/screens/shops_workspace_screen.dart';

/// Root application screen wiring [WsAppShell] with Overview, Shops Workspace,
/// and Shop/Branch detail views.
class WholesaleHomeScreen extends StatelessWidget {
  const WholesaleHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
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
      sidebar: Sidebar(
        collapsed: provider.sidebarCollapsed,
        onToggleCollapse: provider.toggleSidebarCollapsed,
        onAddShop: () => ShopActionsController.addShop(context, provider),
      ),
      drawerBuilder: (drawerContext) => Sidebar(
        width: 288,
        showBorder: false,
        onNavigated: () => Navigator.of(drawerContext).pop(),
        onAddShop: () {
          Navigator.of(drawerContext).pop();
          ShopActionsController.addShop(context, provider);
        },
      ),
      topBarBuilder:
          (
            ctx, {
            required hasSidebar,
            required compact,
            required contentWidth,
          }) {
            final isShopsSection =
                selectedShop == null &&
                provider.section == WorkspaceSection.shops;

            final actions = _buildHeaderActions(
              context,
              provider,
              selectedShop,
              selectedBranch,
              isShopsSection: isShopsSection,
            );

            final title = selectedShop == null
                ? (isShopsSection ? 'Shops Workspace' : 'Stock Overview')
                : (selectedBranch == null
                      ? '${selectedShop.name} — All Branches'
                      : '${selectedShop.name} / ${selectedBranch.name}');

            final inlineActions = selectedShop == null
                ? contentWidth >= 560
                : contentWidth >= 1120;

            return WsTopAppBar(
              title: title,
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
            return ShopDetailsScreen(shop: selectedShop, compact: compact);
          }
          if (provider.section == WorkspaceSection.shops) {
            return ShopsWorkspaceScreen(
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
        SoftButton(
          label: provider.last30DaysOnly ? 'Last 30 Days' : 'All Time',
          icon: RemixIcons.calendar_line,
          onPressed: provider.toggleDateRangeFilter,
        ),
        if (!isShopsSection)
          SoftButton(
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
        PrimaryButton(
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
      SoftButton(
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
      PrimaryButton(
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
      SoftButton(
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
}
