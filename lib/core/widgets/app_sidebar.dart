import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:stock_manager/core/constants/asset_constants.dart';
import 'package:stock_manager/core/provider/theme_provider.dart';
import 'package:stock_manager/core/provider/stock_provider.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import 'app_hover.dart';

/// Brand mark used in the sidebar and drawer.
/// In compact (closed) mode, tapping it opens the sidebar.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false, this.onTap});

  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final mark = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DsRadius.md),
        boxShadow: [
          BoxShadow(
            color: c.primaryStrong.withValues(alpha: c.isDark ? 0.45 : 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DsRadius.md),
        child: Image.asset(
          AssetConstants.raigonLogo,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
        ),
      ),
    );

    if (compact) {
      if (onTap == null) return mark;
      return Tooltip(
        message: 'Open sidebar',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: mark,
          ),
        ),
      );
    }

    return Row(
      children: [
        mark,
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Raigon Stocks',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.heading.copyWith(fontSize: 15.5, letterSpacing: -0.2),
              ),
              Text(
                'Stock Managing System',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.caption.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Navigation rail contents. Rendered persistently on wide screens and inside
class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.onAddShop,
    this.onNavigated,
    this.collapsed = false,
    this.onToggleCollapse,
    this.width = 256,
    this.collapsedWidth = 72,
    this.showBorder = true,
  });

  final VoidCallback onAddShop;

  /// Called after the user picks a destination (used to close the drawer).
  final VoidCallback? onNavigated;

  /// Whether the desktop rail is collapsed to icon-only mode.
  final bool collapsed;

  /// Optional callback to toggle [collapsed] on desktop.
  final VoidCallback? onToggleCollapse;

  final double width;
  final double collapsedWidth;
  final bool showBorder;

  // Below this animated width the expanded layout doesn't fit, so we keep
  // showing the icon-only layout until the sidebar is wide enough.
  static const double _fullLayoutMinWidth = 200;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final provider = context.watch<StockProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final selectedShop = provider.selectedShop;
    final isDark = themeProvider.isDark;
    final targetWidth = collapsed ? collapsedWidth : width;

    final allShops = provider.shops;

    final totalBranches = allShops.fold<int>(
      0,
      (sum, s) => sum + provider.branchesForShop(s.id).length,
    );

    return AnimatedContainer(
      duration: DsMotion.base,
      curve: DsMotion.curve,
      width: targetWidth,
      decoration: BoxDecoration(
        color: c.sidebarBg,
        border: showBorder ? Border(right: BorderSide(color: c.border)) : null,
      ),
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Collapsed if requested, OR if the animation hasn't yet made
            // enough room for the expanded layout (fixes overflow on open).
            final minFull = width < _fullLayoutMinWidth
                ? width
                : _fullLayoutMinWidth;
            final isCollapsed = collapsed || constraints.maxWidth < minFull;

            return SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(c, isCollapsed),
                  Divider(height: 1, color: c.divider),
                  const SizedBox(height: 14),
                  if (!isCollapsed) ...[
                    _sectionLabel(t, 'WORKSPACE'),
                    const SizedBox(height: 6),
                  ],
                  _NavItem(
                    icon: RemixIcons.dashboard_3_line,
                    activeIcon: RemixIcons.dashboard_3_fill,
                    label: 'Overview',
                    collapsed: isCollapsed,
                    active:
                        selectedShop == null &&
                        provider.section == WorkspaceSection.overview,
                    onTap: () {
                      provider.selectSection(WorkspaceSection.overview);
                      onNavigated?.call();
                    },
                  ),
                  _NavItem(
                    icon: RemixIcons.store_2_line,
                    activeIcon: RemixIcons.store_2_fill,
                    label: 'Shops Workspace',
                    trailingCount: allShops.length,
                    collapsed: isCollapsed,
                    active:
                        selectedShop == null &&
                        provider.section == WorkspaceSection.shops,
                    onTap: () {
                      provider.selectSection(WorkspaceSection.shops);
                      onNavigated?.call();
                    },
                  ),
                  const Spacer(),
                  Divider(height: 1, color: c.divider),
                  _buildFooter(
                    c: c,
                    t: t,
                    isCollapsed: isCollapsed,
                    isDark: isDark,
                    shopCount: allShops.length,
                    branchCount: totalBranches,
                    last30Days: provider.last30DaysOnly,
                    onSelectTheme: themeProvider.setThemeMode,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(AppColors c, bool isCollapsed) {
    if (isCollapsed) {
      // Closed: no icon button, just the tappable pulse mark to open.
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Center(child: BrandMark(compact: true, onTap: onToggleCollapse)),
      );
    }

    // Open: brand + collapse icon.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
      child: Row(
        children: [
          const Expanded(child: BrandMark()),
          if (onToggleCollapse != null)
            _CollapseButton(collapsed: false, onTap: onToggleCollapse!),
        ],
      ),
    );
  }

  Widget _buildFooter({
    required AppColors c,
    required AppText t,
    required bool isCollapsed,
    required bool isDark,
    required int shopCount,
    required int branchCount,
    required bool last30Days,
    required ValueChanged<ThemeMode> onSelectTheme,
  }) {
    if (isCollapsed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Tooltip(
            message: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            child: InkWell(
              borderRadius: BorderRadius.circular(DsRadius.md),
              onTap: () =>
                  onSelectTheme(isDark ? ThemeMode.light : ThemeMode.dark),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(DsRadius.md),
                  border: Border.all(color: c.border),
                ),
                child: Icon(
                  isDark ? RemixIcons.sun_line : RemixIcons.moon_line,
                  size: 17,
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: c.surfaceAlt.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(DsRadius.sm),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: c.success.solid,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$shopCount shops • $branchCount branches',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(
                      fontSize: 11.5,
                      color: c.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(DsRadius.pill),
                    border: Border.all(color: c.border),
                  ),
                  child: Text(
                    last30Days ? '30d' : 'All',
                    style: t.caption.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _ThemeSwitch(isDark: isDark, onSelect: onSelectTheme),
        ],
      ),
    );
  }

  Widget _sectionLabel(AppText t, String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Text(text, style: t.label),
  );
}

class _CollapseButton extends StatelessWidget {
  const _CollapseButton({required this.collapsed, required this.onTap});

  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    return Tooltip(
      message: collapsed ? 'Expand sidebar' : 'Collapse sidebar',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DsRadius.sm),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: c.surfaceAlt,
            borderRadius: BorderRadius.circular(DsRadius.sm),
            border: Border.all(color: c.border),
          ),
          child: Icon(
            collapsed
                ? RemixIcons.sidebar_unfold_line
                : RemixIcons.sidebar_fold_line,
            size: 15,
            color: c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.activeIcon,
    this.trailingCount,
    this.collapsed = false,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int? trailingCount;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;

    final leading = Icon(
      active ? (activeIcon ?? icon) : icon,
      size: 18,
      color: active ? c.primary : c.textMuted,
    );

    if (collapsed) {
      final tooltipText = trailingCount != null
          ? '$label ($trailingCount)'
          : label;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Tooltip(
          message: tooltipText,
          child: HoverBuilder(
            child: leading,
            builder: (context, hover, child) => InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(DsRadius.md),
              child: AnimatedContainer(
                duration: DsMotion.fast,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active
                      ? c.primarySoft
                      : (hover ? c.surfaceHover : Colors.transparent),
                  borderRadius: BorderRadius.circular(DsRadius.md),
                  border: Border.all(
                    color: active
                        ? c.primary.withValues(alpha: 0.24)
                        : Colors.transparent,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: HoverBuilder(
        child: Row(
          children: [
            AnimatedContainer(
              duration: DsMotion.fast,
              width: 3,
              height: 16,
              margin: const EdgeInsets.only(right: 9),
              decoration: BoxDecoration(
                color: active ? c.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(DsRadius.pill),
              ),
            ),
            leading,
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.body.copyWith(
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
            if (trailingCount != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: active ? c.surface : c.surfaceAlt,
                  borderRadius: BorderRadius.circular(DsRadius.pill),
                  border: Border.all(
                    color: active
                        ? c.primary.withValues(alpha: 0.18)
                        : c.border,
                  ),
                ),
                child: Text(
                  '$trailingCount',
                  style: t.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: active ? c.primary : c.textMuted,
                  ),
                ),
              ),
          ],
        ),
        builder: (context, hover, child) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DsRadius.md),
          child: AnimatedContainer(
            duration: DsMotion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: active
                  ? c.primarySoft
                  : (hover ? c.surfaceHover : Colors.transparent),
              borderRadius: BorderRadius.circular(DsRadius.md),
              border: Border.all(
                color: active
                    ? c.primary.withValues(alpha: 0.2)
                    : Colors.transparent,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _ThemeSwitch extends StatelessWidget {
  const _ThemeSwitch({required this.isDark, required this.onSelect});

  final bool isDark;
  final ValueChanged<ThemeMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;

    Widget option({
      required IconData icon,
      required String label,
      required bool selected,
      required ThemeMode mode,
      required String tooltip,
    }) {
      return Expanded(
        child: Tooltip(
          message: tooltip,
          child: InkWell(
            onTap: selected ? null : () => onSelect(mode),
            borderRadius: BorderRadius.circular(DsRadius.md - 2),
            child: AnimatedContainer(
              duration: DsMotion.fast,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: selected ? c.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(DsRadius.md - 2),
                boxShadow: selected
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 14,
                    color: selected ? c.primary : c.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: t.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? c.textPrimary : c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(DsRadius.md),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          option(
            icon: RemixIcons.sun_line,
            label: 'Light',
            selected: !isDark,
            mode: ThemeMode.light,
            tooltip: 'Light mode',
          ),
          option(
            icon: RemixIcons.moon_line,
            label: 'Dark',
            selected: isDark,
            mode: ThemeMode.dark,
            tooltip: 'Dark mode',
          ),
        ],
      ),
    );
  }
}
