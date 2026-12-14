import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';
import 'package:stock_manager/features/shops/services/stock_file_parser.dart';

import 'package:stock_manager/core/theme/app_colors.dart';
import 'package:stock_manager/core/theme/app_theme.dart';
import 'package:stock_manager/core/theme/design_tokens.dart';
import 'package:stock_manager/core/widgets/app_buttons.dart';
import 'package:stock_manager/core/widgets/app_dialog.dart';

/// Shared field decoration. Colours, borders and focus ring come from
/// [DsTheme]; only label / hint / icon differ per field.
InputDecoration _fieldDecoration({
  required String label,
  String? hintText,
  IconData? icon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hintText,
    prefixIcon: icon != null ? Icon(icon, size: 18) : null,
  );
}

// ---------------------------------------------------------------------------
// SHOP FORM
// ---------------------------------------------------------------------------

Future<String?> showShopFormDialog(
  BuildContext context, {
  WholesaleShop? existing,
}) {
  final controller = TextEditingController(text: existing?.name ?? '');
  final isEdit = existing != null;

  return showDialog<String>(
    context: context,
    builder: (ctx) {
      final c = AppColors.of(ctx);
      return DialogShell(
        title: isEdit ? 'Rename Wholesale Shop' : 'Add Wholesale Shop',
        subtitle: isEdit
            ? 'Update the wholesale partner name.'
            : 'Add a wholesale partner such as Lulu or Pothys.',
        icon: RemixIcons.store_2_line,
        accent: c.info,
        width: 420,
        body: AppTextField(
          controller: controller,
          autofocus: true,
          label: 'Shop Name',
          hintText: 'e.g. Lulu or Pothys',
          icon: RemixIcons.store_line,
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) Navigator.pop(ctx, v.trim());
          },
        ),
        actions: [
          SoftButton(label: 'Cancel', onPressed: () => Navigator.pop(ctx)),
          PrimaryButton(
            label: isEdit ? 'Save Changes' : 'Add Shop',
            icon: isEdit ? RemixIcons.check_line : RemixIcons.add_line,
            onPressed: () {
              final v = controller.text.trim();
              if (v.isNotEmpty) Navigator.pop(ctx, v);
            },
          ),
        ],
      );
    },
  );
}

// ---------------------------------------------------------------------------
// BRANCH FORM
// ---------------------------------------------------------------------------

class BranchFormResult {
  const BranchFormResult({
    required this.name,
    required this.siteCodes,
    required this.addressKeywords,
    required this.lowStockThreshold,
  });

  final String name;
  final List<String> siteCodes;
  final List<String> addressKeywords;
  final int lowStockThreshold;
}

Future<BranchFormResult?> showBranchFormDialog(
  BuildContext context, {
  WholesaleBranch? existing,
  String? initialSiteCode,
  String? initialName,
}) {
  final isEdit = existing != null;
  final nameCtrl = TextEditingController(
    text: existing?.name ?? initialName ?? '',
  );
  final siteCtrl = TextEditingController(
    text: existing != null
        ? existing.siteCodes.join(', ')
        : (initialSiteCode ?? ''),
  );
  final kwCtrl = TextEditingController(
    text: existing != null ? existing.addressKeywords.join(', ') : '',
  );
  final thresholdCtrl = TextEditingController(
    text: '${existing?.lowStockThreshold ?? 5}',
  );

  return showDialog<BranchFormResult>(
    context: context,
    builder: (ctx) {
      final c = AppColors.of(ctx);
      return DialogShell(
        title: isEdit ? 'Edit Branch Settings' : 'Add Branch / Site',
        subtitle: 'Link invoice address keywords for auto-matching.',
        icon: RemixIcons.map_pin_2_line,
        accent: c.success,
        width: 460,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: nameCtrl,
              autofocus: true,
              label: 'Branch Name',
              hintText: 'e.g. Lulu Hypermarket, Kochi',
              icon: RemixIcons.building_2_line,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: kwCtrl,
              label: 'Invoice Address Keywords (optional)',
              hintText: 'e.g. kochi, edapally, ernakulam',
              icon: RemixIcons.search_eye_line,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: thresholdCtrl,
              keyboardType: TextInputType.number,
              label: 'Low Stock Alert Limit (pcs)',
              hintText: '5',
              icon: RemixIcons.notification_3_line,
            ),
          ],
        ),
        actions: [
          SoftButton(label: 'Cancel', onPressed: () => Navigator.pop(ctx)),
          PrimaryButton(
            label: isEdit ? 'Save Branch' : 'Create Branch',
            icon: RemixIcons.check_line,
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final siteCodes = siteCtrl.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              final keywords = kwCtrl.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              final threshold = (int.tryParse(thresholdCtrl.text.trim()) ?? 5)
                  .clamp(1, 999);
              Navigator.pop(
                ctx,
                BranchFormResult(
                  name: name,
                  siteCodes: siteCodes,
                  addressKeywords: keywords,
                  lowStockThreshold: threshold,
                ),
              );
            },
          ),
        ],
      );
    },
  );
}

// ---------------------------------------------------------------------------
// MAP SITE CODE
// ---------------------------------------------------------------------------

Future<String?> showMapSiteCodeDialog(
  BuildContext context, {
  required String siteCode,
  String? siteNameHint,
  String? initialBranchId,
  required List<WholesaleBranch> existingBranches,
  required Future<WholesaleBranch> Function(String name, String siteCode)
  onCreateBranch,
}) async {
  final isDefaultSite = siteCode.trim().toLowerCase() == 'default';
  final resolvedInitialId =
      (initialBranchId != null &&
          existingBranches.any((b) => b.id == initialBranchId))
      ? initialBranchId
      : (existingBranches.isNotEmpty ? existingBranches.first.id : null);
  final selectedBranchIdNotifier = ValueNotifier<String?>(resolvedInitialId);
  final createNewNotifier = ValueNotifier<bool>(existingBranches.isEmpty);
  final newNameCtrl = TextEditingController(
    text: siteNameHint ?? (isDefaultSite ? '' : 'Site $siteCode'),
  );

  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final c = AppColors.of(ctx);
      return ValueListenableBuilder<bool>(
        valueListenable: createNewNotifier,
        builder: (ctx, createNew, _) => ValueListenableBuilder<String?>(
          valueListenable: selectedBranchIdNotifier,
          builder: (ctx, selectedBranchId, _) => DialogShell(
            title: isDefaultSite
                ? 'Select Target Branch'
                : 'Map New Site Code: $siteCode',
            subtitle: isDefaultSite
                ? 'This report has no site code column. Choose which branch to add it to.'
                : siteNameHint != null
                ? 'Report contains "$siteNameHint" ($siteCode). Link it once.'
                : 'Link site code "$siteCode" to a branch once to remember it.',
            icon: RemixIcons.links_line,
            accent: c.warning,
            width: 460,
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (existingBranches.isNotEmpty) ...[
                  _ModeToggle(
                    leftLabel: 'Existing Branch',
                    rightLabel: 'Create New Branch',
                    isRightSelected: createNew,
                    onChanged: (v) => createNewNotifier.value = v,
                  ),
                  const SizedBox(height: 14),
                ],
                if (!createNew && existingBranches.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: selectedBranchId,
                    isExpanded: true,
                    dropdownColor: c.surface,
                    borderRadius: BorderRadius.circular(DsRadius.lg),
                    decoration: _fieldDecoration(
                      label: 'Select Target Branch',
                      icon: RemixIcons.building_2_line,
                    ),
                    items: existingBranches
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(
                              b.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => selectedBranchIdNotifier.value = v,
                  ),
                if (createNew)
                  AppTextField(
                    controller: newNameCtrl,
                    autofocus: true,
                    label: 'New Branch Name',
                    hintText: 'e.g. Lulu Trivandrum',
                    icon: RemixIcons.building_2_line,
                  ),
              ],
            ),
            actions: [
              SoftButton(
                label: 'Skip Site',
                onPressed: () => Navigator.pop(ctx),
              ),
              PrimaryButton(
                label: 'Save & Continue',
                icon: RemixIcons.check_line,
                onPressed: () async {
                  if (createNew) {
                    final name = newNameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final created = await onCreateBranch(name, siteCode);
                    if (ctx.mounted) Navigator.pop(ctx, created.id);
                  } else if (selectedBranchId != null) {
                    Navigator.pop(ctx, selectedBranchId);
                  }
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// INVOICE PREVIEW
// ---------------------------------------------------------------------------

class InvoiceConfirmResult {
  const InvoiceConfirmResult({
    required this.branchId,
    required this.invoiceNumber,
  });

  final String branchId;
  final String invoiceNumber;
}

Future<InvoiceConfirmResult?> showInvoicePreviewDialog(
  BuildContext context, {
  required ParsedInvoicePdf parsed,
  required List<WholesaleBranch> branches,
  required String? initialBranchId,
}) {
  String? branchId =
      initialBranchId ?? (branches.isNotEmpty ? branches.first.id : null);
  final invCtrl = TextEditingController(text: parsed.invoiceNumber);

  return showDialog<InvoiceConfirmResult>(
    context: context,
    builder: (ctx) {
      final c = AppColors.of(ctx);
      final t = AppText.of(c.textPrimary, c.textMuted);
      final narrow = MediaQuery.sizeOf(ctx).width < 560;

      final invoiceField = AppTextField(
        controller: invCtrl,
        label: 'Invoice Number',
        icon: RemixIcons.file_list_3_line,
      );
      final branchField = DropdownButtonFormField<String>(
        initialValue: branchId,
        isExpanded: true,
        dropdownColor: c.surface,
        borderRadius: BorderRadius.circular(DsRadius.lg),
        decoration: _fieldDecoration(
          label: 'Target Branch',
          icon: RemixIcons.building_2_line,
        ),
        items: branches
            .map(
              (b) => DropdownMenuItem(
                value: b.id,
                child: Text(b.name, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (v) => branchId = v,
      );

      return DialogShell(
        title: 'Confirm Tax Invoice',
        subtitle:
            '${parsed.items.length} items extracted • Total ${parsed.totalQty} pcs',
        icon: RemixIcons.file_pdf_2_line,
        accent: c.info,
        width: 580,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (narrow) ...[
              invoiceField,
              const SizedBox(height: 12),
              branchField,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: invoiceField),
                  const SizedBox(width: 12),
                  Expanded(child: branchField),
                ],
              ),
            if (parsed.consigneeText.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(DsRadius.md),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      RemixIcons.map_pin_2_line,
                      size: 15,
                      color: c.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Consignee: ${parsed.consigneeText}',
                        style: t.caption.copyWith(fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DsRadius.lg),
                border: Border.all(color: c.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Container(
                    color: c.surfaceAlt,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('ARTICLE & DESCRIPTION', style: t.label),
                        ),
                        Text('QTY', style: t.label),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: parsed.items.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: c.divider),
                      itemBuilder: (_, i) {
                        final item = parsed.items[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: item.articleCode,
                                        style: t.body.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '  —  ${item.description}',
                                        style: t.body.copyWith(
                                          fontSize: 13,
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${item.quantity} pcs',
                                style: t.numberStrong.copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SoftButton(label: 'Cancel', onPressed: () => Navigator.pop(ctx)),
          PrimaryButton(
            label: 'Save Invoice',
            icon: RemixIcons.check_line,
            onPressed: () {
              final invNo = invCtrl.text.trim();
              if (invNo.isEmpty || branchId == null) return;
              Navigator.pop(
                ctx,
                InvoiceConfirmResult(branchId: branchId!, invoiceNumber: invNo),
              );
            },
          ),
        ],
      );
    },
  );
}

// ---------------------------------------------------------------------------
// STOCK ADJUSTMENT
// ---------------------------------------------------------------------------

class AdjustmentResult {
  const AdjustmentResult({required this.delta, required this.reason});
  final int delta;
  final String reason;
}

Future<AdjustmentResult?> showAdjustmentDialog(
  BuildContext context, {
  required BranchStockSummaryRow row,
}) {
  final qtyCtrl = TextEditingController();
  final reasonCtrl = TextEditingController();
  final isRemovalNotifier = ValueNotifier<bool>(false);

  return showDialog<AdjustmentResult>(
    context: context,
    builder: (ctx) {
      final c = AppColors.of(ctx);
      return ValueListenableBuilder<bool>(
        valueListenable: isRemovalNotifier,
        builder: (ctx, isRemoval, _) => DialogShell(
          title: 'Adjust Stock: ${row.articleCode}',
          subtitle: row.description,
          icon: RemixIcons.equalizer_line,
          accent: c.violet,
          width: 440,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ModeToggle(
                leftLabel: 'Add Stock (+)',
                rightLabel: 'Return / Remove (-)',
                isRightSelected: isRemoval,
                onChanged: (v) => isRemovalNotifier.value = v,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: qtyCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                label: 'Quantity (pcs)',
                hintText: 'Enter piece count',
                icon: RemixIcons.stack_line,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: reasonCtrl,
                label: 'Reason',
                hintText: 'e.g. Previous delivery count / Damaged return',
                icon: RemixIcons.edit_line,
              ),
            ],
          ),
          actions: [
            SoftButton(label: 'Cancel', onPressed: () => Navigator.pop(ctx)),
            PrimaryButton(
              label: 'Apply Adjustment',
              icon: RemixIcons.check_line,
              onPressed: () {
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                if (qty <= 0) return;
                Navigator.pop(
                  ctx,
                  AdjustmentResult(
                    delta: isRemoval ? -qty : qty,
                    reason: reasonCtrl.text.trim(),
                  ),
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// TWO-OPTION TOGGLE
// ---------------------------------------------------------------------------

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
    required this.leftLabel,
    required this.rightLabel,
    required this.isRightSelected,
    required this.onChanged,
  });

  final String leftLabel;
  final String rightLabel;
  final bool isRightSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(DsRadius.lg),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: leftLabel,
              active: !isRightSelected,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ModeTab(
              label: rightLabel,
              active: isRightSelected,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DsRadius.md),
      child: AnimatedContainer(
        duration: DsMotion.fast,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? c.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(DsRadius.md),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: c.shadow.withValues(alpha: c.isDark ? 0.3 : 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.body.copyWith(
            fontSize: 13,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? c.primary : c.textMuted,
          ),
        ),
      ),
    );
  }
}
