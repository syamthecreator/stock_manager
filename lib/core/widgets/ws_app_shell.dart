import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';

import '../theme/ds_colors.dart';
import '../theme/ds_theme.dart';
import '../theme/ds_tokens.dart';
import 'ds_buttons.dart';

/// A single item in [WsBreadcrumbs].
@immutable
class WsBreadcrumbItem {
  const WsBreadcrumbItem(this.label, {this.onTap, this.active = false});

  final String label;
  final VoidCallback? onTap;
  final bool active;
}

/// Interactive breadcrumb trail rendered in [WsTopAppBar].
class WsBreadcrumbs extends StatelessWidget {
  const WsBreadcrumbs({super.key, required this.items});

  final List<WsBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Icon(
                RemixIcons.arrow_right_s_line,
                size: 13,
                color: c.textMuted,
              ),
            ),
          _buildCrumb(c, t, items[i]),
        ],
      ],
    );
  }

  Widget _buildCrumb(DsColors c, DsText t, WsBreadcrumbItem item) {
    final text = Text(
      item.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: t.caption.copyWith(
        fontSize: 11.5,
        fontWeight: item.active ? FontWeight.w700 : FontWeight.w500,
        color: item.active ? c.primary : c.textMuted,
      ),
    );
    if (item.onTap == null) return text;
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(DsRadius.sm - 2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: text,
      ),
    );
  }
}

/// Top header bar for [WsAppShell] with breadcrumbs, title, sync status, and
/// responsive action placement.
class WsTopAppBar extends StatelessWidget {
  const WsTopAppBar({
    super.key,
    required this.breadcrumbs,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.hasSidebar,
    required this.compact,
    required this.inlineActions,
    this.busy = false,
    this.showMobileThemeToggle = false,
    this.isDark = false,
    this.onToggleTheme,
  });

  final List<WsBreadcrumbItem> breadcrumbs;
  final String title;
  final String subtitle;
  final List<Widget> actions;
  final bool hasSidebar;
  final bool compact;
  final bool inlineActions;
  final bool busy;
  final bool showMobileThemeToggle;
  final bool isDark;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 24,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: c.sidebarBg,
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (!hasSidebar) ...[
                  DsIconButton(
                    icon: RemixIcons.menu_2_line,
                    tooltip: 'Open menu',
                    onTap: () => Scaffold.of(context).openDrawer(),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WsBreadcrumbs(items: breadcrumbs),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.title.copyWith(fontSize: compact ? 17 : 20),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: compact ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.caption,
                      ),
                    ],
                  ),
                ),
                if (busy)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: c.primarySoft,
                        borderRadius: BorderRadius.circular(DsRadius.pill),
                        border: Border.all(
                          color: c.primary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: c.primary,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Syncing',
                            style: t.caption.copyWith(
                              color: c.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (showMobileThemeToggle &&
                    !hasSidebar &&
                    onToggleTheme != null) ...[
                  const SizedBox(width: 12),
                  DsIconButton(
                    icon: isDark ? RemixIcons.sun_line : RemixIcons.moon_line,
                    tooltip: 'Toggle Theme',
                    onTap: onToggleTheme,
                  ),
                ],
                if (inlineActions) ...[
                  const SizedBox(width: 16),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    actions[i],
                  ],
                ],
              ],
            ),
            if (!inlineActions && actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 10, runSpacing: 10, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

/// Responsive application shell combining a persistent desktop sidebar (or
/// mobile [Drawer]), [WsTopAppBar], and animated content canvas.
class WsAppShell extends StatelessWidget {
  const WsAppShell({
    super.key,
    required this.sidebar,
    required this.drawerBuilder,
    required this.topBarBuilder,
    required this.body,
    required this.bodyKey,
    this.sidebarWidth = 256.0,
    this.loading = false,
  });

  final Widget sidebar;
  final double sidebarWidth;
  final Widget Function(BuildContext drawerContext) drawerBuilder;
  final Widget Function(
    BuildContext context, {
    required bool hasSidebar,
    required bool compact,
    required double contentWidth,
  })
  topBarBuilder;
  final Widget body;
  final Key bodyKey;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final width = MediaQuery.sizeOf(context).width;
    final hasSidebar = DsBreakpoints.hasSidebar(width);
    final compact = DsBreakpoints.isCompact(width);
    final hPad = compact ? 14.0 : 24.0;

    return Scaffold(
      backgroundColor: c.pageBg,
      drawer: hasSidebar
          ? null
          : Drawer(width: 288, child: Builder(builder: drawerBuilder)),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasSidebar) sidebar,
          Expanded(
            child: Column(
              children: [
                Builder(
                  builder: (ctx) => topBarBuilder(
                    ctx,
                    hasSidebar: hasSidebar,
                    compact: compact,
                    contentWidth: width - (hasSidebar ? sidebarWidth : 0.0),
                  ),
                ),
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 24),
                          child: AnimatedSwitcher(
                            duration: DsMotion.base,
                            switchInCurve: DsMotion.curve,
                            layoutBuilder: (current, previous) => Stack(
                              fit: StackFit.expand,
                              children: [...previous, ?current],
                            ),
                            child: KeyedSubtree(key: bodyKey, child: body),
                          ),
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
