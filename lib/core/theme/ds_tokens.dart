import 'package:material_ui/material_ui.dart';

/// Spacing scale (4pt grid).
abstract final class DsSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Corner radii.
abstract final class DsRadius {
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 18;
  static const double pill = 999;
}

/// Animation timings.
abstract final class DsMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 700);
  static const Curve curve = Curves.easeOutCubic;
}

/// Responsive breakpoints.
abstract final class DsBreakpoints {
  /// Below this width: phone layout (drawer navigation, stacked content).
  static const double compact = 720;

  /// Width at which the persistent sidebar is shown.
  static const double sidebar = 960;

  /// Wide desktop layouts (side-by-side charts, 4-up KPI rows).
  static const double wide = 1180;

  static bool isCompact(double width) => width < compact;
  static bool hasSidebar(double width) => width >= sidebar;
}

const List<String> _fontFallback = [
  'Inter',
  'SF Pro Text',
  'Segoe UI',
  'Roboto',
  'Helvetica Neue',
  'Arial',
];

const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

/// Typography scale. Colours are applied at the call site via [DsText.of].
class DsText {
  const DsText._(this._primary, this._muted);

  final Color _primary;
  final Color _muted;

  static DsText of(Color primary, Color muted) => DsText._(primary, muted);

  TextStyle _s(
    double size,
    FontWeight w,
    Color c, {
    double? height,
    double? spacing,
    bool tabular = false,
  }) => TextStyle(
    fontSize: size,
    fontWeight: w,
    color: c,
    height: height,
    letterSpacing: spacing,
    fontFamilyFallback: _fontFallback,
    fontFeatures: tabular ? _tabular : null,
  );

  TextStyle get display => _s(
    28,
    FontWeight.w800,
    _primary,
    height: 1.15,
    spacing: -0.6,
    tabular: true,
  );
  TextStyle get title =>
      _s(20, FontWeight.w700, _primary, height: 1.25, spacing: -0.3);
  TextStyle get heading =>
      _s(16, FontWeight.w700, _primary, height: 1.3, spacing: -0.1);
  TextStyle get subheading => _s(14.5, FontWeight.w600, _primary, height: 1.35);
  TextStyle get body => _s(13.5, FontWeight.w500, _primary, height: 1.4);
  TextStyle get bodyMuted => _s(13, FontWeight.w400, _muted, height: 1.4);
  TextStyle get caption => _s(
    12,
    FontWeight.w400,
    _muted,
    height: 1.35,
    tabular: true,
  );
  TextStyle get label =>
      _s(11, FontWeight.w700, _muted, height: 1.2, spacing: 0.7);
  TextStyle get number =>
      _s(13.5, FontWeight.w500, _primary, height: 1.3, tabular: true);
  TextStyle get numberStrong =>
      _s(14, FontWeight.w700, _primary, height: 1.3, tabular: true);
  TextStyle get button => _s(13, FontWeight.w600, _primary, height: 1.2);
}
