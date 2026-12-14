import 'package:material_ui/material_ui.dart';

/// Semantic accent used for KPI tiles, status pills and chart series.
@immutable
class DsAccent {
  const DsAccent({
    required this.solid,
    required this.soft,
    required this.onSoft,
    required this.line,
  });

  /// Strong colour used for icons, dots, chart fills.
  final Color solid;

  /// Subtle tinted background (tiles, pills, banners).
  final Color soft;

  /// Readable foreground to place on [soft].
  final Color onSoft;

  /// Hairline border to use with [soft].
  final Color line;
}

/// Central colour system for the presentation layer.
///
/// Resolve with [DsColors.of] (brightness aware) – never hard-code colours in
/// screens or widgets.
@immutable
class DsColors {
  const DsColors._({
    required this.isDark,
    required this.pageBg,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceHover,
    required this.sidebarBg,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryStrong,
    required this.primarySoft,
    required this.onPrimary,
    required this.focusRing,
    required this.shadow,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.violet,
    required this.neutral,
  });

  final bool isDark;

  // Surfaces
  final Color pageBg;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceHover;
  final Color sidebarBg;

  // Lines
  final Color border;
  final Color borderStrong;
  final Color divider;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  // Brand
  final Color primary;
  final Color primaryStrong;
  final Color primarySoft;
  final Color onPrimary;
  final Color focusRing;
  final Color shadow;

  // Semantic accents
  final DsAccent info;
  final DsAccent success;
  final DsAccent warning;
  final DsAccent danger;
  final DsAccent violet;
  final DsAccent neutral;

  LinearGradient get brandGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryStrong, primary],
      );

  /// Series colours for charts, in order of use.
  List<Color> get chartSeries =>
      [info.solid, success.solid, violet.solid, warning.solid, danger.solid];

  List<BoxShadow> get softShadow => [
        BoxShadow(
          color: shadow.withValues(alpha: isDark ? 0.28 : 0.05),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: shadow.withValues(alpha: isDark ? 0.18 : 0.03),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ];

  List<BoxShadow> get liftedShadow => [
        BoxShadow(
          color: shadow.withValues(alpha: isDark ? 0.45 : 0.10),
          blurRadius: 32,
          offset: const Offset(0, 14),
        ),
      ];

  static DsColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  // -------------------------------------------------------------------------
  // LIGHT
  // -------------------------------------------------------------------------
  static const DsColors light = DsColors._(
    isDark: false,
    pageBg: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF1F5F9),
    surfaceHover: Color(0xFFF8FAFC),
    sidebarBg: Color(0xFFFFFFFF),
    border: Color(0xFFE2E8F0),
    borderStrong: Color(0xFFCBD5E1),
    divider: Color(0xFFF1F5F9),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    primary: Color(0xFF6366F1),
    primaryStrong: Color(0xFF4F46E5),
    primarySoft: Color(0xFFEEF2FF),
    onPrimary: Color(0xFFFFFFFF),
    focusRing: Color(0xFF818CF8),
    shadow: Color(0xFF0F172A),
    info: DsAccent(
      solid: Color(0xFF3B82F6),
      soft: Color(0xFFEFF6FF),
      onSoft: Color(0xFF1D4ED8),
      line: Color(0xFFBFDBFE),
    ),
    success: DsAccent(
      solid: Color(0xFF10B981),
      soft: Color(0xFFECFDF5),
      onSoft: Color(0xFF047857),
      line: Color(0xFFA7F3D0),
    ),
    warning: DsAccent(
      solid: Color(0xFFF59E0B),
      soft: Color(0xFFFFFBEB),
      onSoft: Color(0xFFB45309),
      line: Color(0xFFFDE68A),
    ),
    danger: DsAccent(
      solid: Color(0xFFF43F5E),
      soft: Color(0xFFFFF1F2),
      onSoft: Color(0xFFBE123C),
      line: Color(0xFFFECDD3),
    ),
    violet: DsAccent(
      solid: Color(0xFF8B5CF6),
      soft: Color(0xFFF5F3FF),
      onSoft: Color(0xFF6D28D9),
      line: Color(0xFFDDD6FE),
    ),
    neutral: DsAccent(
      solid: Color(0xFF64748B),
      soft: Color(0xFFF1F5F9),
      onSoft: Color(0xFF334155),
      line: Color(0xFFE2E8F0),
    ),
  );

  // -------------------------------------------------------------------------
  // DARK (Obsidian / Slate Hierarchy)
  // -------------------------------------------------------------------------
  static const DsColors dark = DsColors._(
    isDark: true,
    pageBg: Color(0xFF090A0F),
    surface: Color(0xFF11131A),
    surfaceAlt: Color(0xFF161923),
    surfaceHover: Color(0xFF1A1E2B),
    sidebarBg: Color(0xFF0C0E14),
    border: Color(0x14FFFFFF),
    borderStrong: Color(0x24FFFFFF),
    divider: Color(0x12FFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF7D8599),
    primary: Color(0xFF6366F1),
    primaryStrong: Color(0xFF4F46E5),
    primarySoft: Color(0x246366F1),
    onPrimary: Color(0xFFFFFFFF),
    focusRing: Color(0xFF818CF8),
    shadow: Color(0xFF000000),
    info: DsAccent(
      solid: Color(0xFF60A5FA),
      soft: Color(0x1F3B82F6),
      onSoft: Color(0xFF93C5FD),
      line: Color(0x3D3B82F6),
    ),
    success: DsAccent(
      solid: Color(0xFF10B981),
      soft: Color(0x1F10B981),
      onSoft: Color(0xFF6EE7B7),
      line: Color(0x3D10B981),
    ),
    warning: DsAccent(
      solid: Color(0xFFF59E0B),
      soft: Color(0x1FF59E0B),
      onSoft: Color(0xFFFCD34D),
      line: Color(0x3DF59E0B),
    ),
    danger: DsAccent(
      solid: Color(0xFFF43F5E),
      soft: Color(0x1FF43F5E),
      onSoft: Color(0xFFFDA4AF),
      line: Color(0x3DF43F5E),
    ),
    violet: DsAccent(
      solid: Color(0xFF8B5CF6),
      soft: Color(0x1F8B5CF6),
      onSoft: Color(0xFFC4B5FD),
      line: Color(0x3D8B5CF6),
    ),
    neutral: DsAccent(
      solid: Color(0xFF94A3B8),
      soft: Color(0x1A94A3B8),
      onSoft: Color(0xFFCBD5E1),
      line: Color(0x2E94A3B8),
    ),
  );
}
