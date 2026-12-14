import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'design_tokens.dart';

/// Builds a [ThemeData] for the presentation layer from [DsColors].
///
/// The app-level theme lives outside `presentation/`, so screens and dialogs
/// are wrapped in [DsThemeScope] which layers this theme on top of whatever
/// the host application provides. Everything that Material renders on its
/// own (menus, dropdowns, tooltips, expansion tiles, scrollbars, text
/// selection) therefore matches the design system.
abstract final class AppTheme {
  static ThemeData build(BuildContext context) {
    final base = Theme.of(context);
    final c = AppColors.of(context);
    final t = AppText.of(c.textPrimary, c.textMuted);

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(DsRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      brightness: c.isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: c.pageBg,
      canvasColor: c.surface,
      colorScheme: base.colorScheme.copyWith(
        brightness: c.isDark ? Brightness.dark : Brightness.light,
        primary: c.primary,
        onPrimary: c.onPrimary,
        secondary: c.success.solid,
        error: c.danger.solid,
        surface: c.surface,
        onSurface: c.textPrimary,
        outline: c.border,
        outlineVariant: c.divider,
      ),
      dividerColor: c.divider,
      dividerTheme: DividerThemeData(color: c.divider, space: 1, thickness: 1),
      splashFactory: InkRipple.splashFactory,
      hoverColor: c.surfaceHover,
      highlightColor: Colors.transparent,
      splashColor: c.primary.withValues(alpha: 0.08),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primary.withValues(alpha: 0.28),
        selectionHandleColor: c.primary,
      ),
      iconTheme: IconThemeData(color: c.textSecondary, size: 18),
      textTheme: base.textTheme.apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
        fontFamilyFallback: const [
          'Inter',
          'SF Pro Text',
          'Segoe UI',
          'Roboto',
          'Helvetica Neue',
          'Arial',
        ],
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: c.surface,
        hintStyle: t.bodyMuted.copyWith(
          color: c.textMuted.withValues(alpha: 0.8),
        ),
        labelStyle: t.bodyMuted,
        floatingLabelStyle: t.caption.copyWith(
          color: c.primary,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: c.textMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: border(c.border),
        enabledBorder: border(c.border),
        focusedBorder: border(c.primary, 1.6),
        errorBorder: border(c.danger.solid),
        focusedErrorBorder: border(c.danger.solid, 1.6),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: c.shadow.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DsRadius.lg),
          side: BorderSide(color: c.border),
        ),
        textStyle: t.body,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: t.body,
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DsRadius.xl),
          side: BorderSide(color: c.border),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: c.sidebarBg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 350),
        decoration: BoxDecoration(
          color: c.isDark ? c.surfaceAlt : c.textPrimary,
          borderRadius: BorderRadius.circular(DsRadius.sm),
          border: c.isDark ? Border.all(color: c.borderStrong) : null,
        ),
        textStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: c.isDark ? c.textPrimary : c.surface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: c.textSecondary,
        collapsedIconColor: c.textMuted,
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        textColor: c.textPrimary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.surfaceAlt,
        circularTrackColor: c.surfaceAlt,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(DsRadius.pill),
        thumbColor: WidgetStatePropertyAll(c.borderStrong),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          textStyle: t.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsRadius.md),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        contentTextStyle: t.body,
      ),
    );
  }
}

/// Layers the design-system theme over the host theme for its subtree.
class ThemeScope extends StatelessWidget {
  const ThemeScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 380);
    const curve = Curves.easeInOutCubic;
    return AnimatedTheme(
      data: AppTheme.build(context),
      duration: duration,
      curve: curve,
      child: AnimatedDefaultTextStyle(
        duration: duration,
        curve: curve,
        style: DefaultTextStyle.of(context).style
            .copyWith(color: AppColors.of(context).textPrimary),
        child: child,
      ),
    );
  }
}

/// Convenience accessors so widgets read `context.ds` / `context.dsText`.
extension Context on BuildContext {
  AppColors get ds => AppColors.of(this);
  AppText get dsText {
    final c = AppColors.of(this);
    return AppText.of(c.textPrimary, c.textMuted);
  }
}
