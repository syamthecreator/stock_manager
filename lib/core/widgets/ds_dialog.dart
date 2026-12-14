import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';

import '../theme/ds_colors.dart';
import '../theme/ds_theme.dart';
import '../theme/ds_tokens.dart';
import 'ds_buttons.dart';

/// Shared dialog chrome: icon tile, title/subtitle, scrollable body, actions.
///
/// Always wraps itself in [DsThemeScope] so form fields and menus inside the
/// dialog pick up the design-system theme.
class DsDialogShell extends StatelessWidget {
  const DsDialogShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.body,
    required this.actions,
    this.width = 460,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final DsAccent accent;
  final Widget body;
  final List<Widget> actions;
  final double width;

  @override
  Widget build(BuildContext context) {
    return DsThemeScope(
      child: Builder(
        builder: (context) {
          final c = context.ds;
          final t = context.dsText;
          final narrow = MediaQuery.sizeOf(context).width < 480;
          return Dialog(
            backgroundColor: c.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            insetPadding: EdgeInsets.symmetric(
              horizontal: narrow ? 14 : 24,
              vertical: 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DsRadius.xl + 4),
              side: BorderSide(color: c.border),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(DsRadius.xl + 4),
                  boxShadow: c.liftedShadow,
                ),
                padding: EdgeInsets.all(narrow ? 18 : 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent.soft,
                            borderRadius: BorderRadius.circular(DsRadius.lg),
                            border: Border.all(color: accent.line),
                          ),
                          child: Icon(icon, color: accent.solid, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: t.heading.copyWith(fontSize: 17),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  subtitle,
                                  style: t.caption.copyWith(fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        DsIconButton(
                          icon: RemixIcons.close_line,
                          tooltip: 'Close',
                          size: 34,
                          iconSize: 18,
                          bordered: false,
                          color: c.textMuted,
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Divider(height: 1, color: c.divider),
                    const SizedBox(height: 18),
                    Flexible(child: SingleChildScrollView(child: body)),
                    const SizedBox(height: 22),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 10,
                      runSpacing: 10,
                      children: actions,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Confirmation dialog. Resolves to `true` only when confirmed.
Future<bool> showDsConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final c = DsColors.of(ctx);
      return DsDialogShell(
        title: title,
        subtitle: 'This action cannot be undone.',
        icon: RemixIcons.error_warning_line,
        accent: c.danger,
        width: 420,
        body: Builder(
          builder: (ctx) => Text(
            message,
            style: ctx.dsText.body.copyWith(
              color: ctx.ds.textSecondary,
              height: 1.5,
            ),
          ),
        ),
        actions: [
          DsSoftButton(
            label: 'Cancel',
            onPressed: () => Navigator.pop(ctx, false),
          ),
          DsPrimaryButton(
            label: confirmLabel,
            icon: RemixIcons.delete_bin_line,
            danger: true,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Floating toast-style snack bar.
void showDsSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final c = DsColors.of(context);
  final t = DsText.of(c.textPrimary, c.textMuted);
  final accent = isError ? c.danger : c.success;
  final width = MediaQuery.sizeOf(context).width;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      width: width > 560 ? 520 : null,
      margin: width > 560 ? null : const EdgeInsets.fromLTRB(14, 0, 14, 16),
      padding: EdgeInsets.zero,
      duration: Duration(seconds: isError ? 5 : 3),
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(DsRadius.lg),
          border: Border.all(color: accent.line),
          boxShadow: c.liftedShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: accent.soft,
                borderRadius: BorderRadius.circular(DsRadius.sm),
              ),
              child: Icon(
                isError
                    ? RemixIcons.error_warning_line
                    : RemixIcons.checkbox_circle_line,
                size: 17,
                color: accent.solid,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: t.body.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Reusable themed form field for dialogs and modal forms.
class DsTextField extends StatelessWidget {
  const DsTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.icon,
    this.autofocus = false,
    this.keyboardType,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final IconData? icon;
  final bool autofocus;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: keyboardType,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: icon != null ? Icon(icon, size: 18) : null,
      ),
    );
  }
}
