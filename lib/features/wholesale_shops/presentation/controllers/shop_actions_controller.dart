import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wholesale_stock/core/provider/wholesale_stock_provider.dart';
import 'package:wholesale_stock/core/utils/csv_download.dart';
import 'package:wholesale_stock/core/widgets/ds_dialog.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';
import 'package:wholesale_stock/features/wholesale_shops/presentation/widgets/ws_dialogs.dart';
import 'package:wholesale_stock/features/wholesale_shops/services/pdf_text_extractor.dart';
import 'package:wholesale_stock/features/wholesale_shops/services/wholesale_parsers.dart';
import 'package:wholesale_stock/features/wholesale_shops/services/xlsx_to_csv_converter.dart';

/// Orchestrates shop/branch CRUD, PDF/Excel/CSV uploads, stock adjustments,
/// and CSV export for the wholesale stock workspace.
abstract final class ShopActionsController {
  static Future<void> addShop(
    BuildContext context,
    WholesaleStockProvider provider,
  ) async {
    final name = await showShopFormDialog(context);
    if (name != null && context.mounted) {
      await provider.addShop(name);
    }
  }

  static Future<void> addBranch(
    BuildContext context,
    WholesaleStockProvider provider,
    String shopId,
  ) async {
    final res = await showBranchFormDialog(context);
    if (res != null && context.mounted) {
      final branch = await provider.addBranch(
        shopId: shopId,
        name: res.name,
        siteCodes: res.siteCodes,
        addressKeywords: res.addressKeywords,
        lowStockThreshold: res.lowStockThreshold,
      );
      provider.selectBranch(branch.id);
    }
  }

  static Future<void> editBranch(
    BuildContext context,
    WholesaleStockProvider provider,
    WholesaleBranch branch,
  ) async {
    final res = await showBranchFormDialog(context, existing: branch);
    if (res != null && context.mounted) {
      await provider.updateBranch(
        branch.copyWith(
          name: res.name,
          siteCodes: res.siteCodes,
          addressKeywords: res.addressKeywords,
          lowStockThreshold: res.lowStockThreshold,
        ),
      );
    }
  }

  static Future<void> deleteBranch(
    BuildContext context,
    WholesaleStockProvider provider,
    WholesaleBranch branch,
  ) async {
    final ok = await showDsConfirmDialog(
      context,
      title: 'Delete Branch',
      message:
          'Delete "${branch.name}" and all its uploaded invoices and reports?',
    );
    if (ok && context.mounted) {
      await provider.deleteBranch(branch.id);
    }
  }

  static Future<void> uploadInvoicePdf(
    BuildContext context,
    WholesaleStockProvider provider,
    WholesaleShop shop,
    WholesaleBranch? selectedBranch,
  ) async {
    final branches = provider.branchesForShop(shop.id);
    if (branches.isEmpty) {
      if (context.mounted) {
        showDsSnackBar(
          context,
          'Please add at least one branch before uploading.',
          isError: true,
        );
      }
      return;
    }

    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (picked.isEmpty) return;

    final file = picked.first;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return;

    provider.setBusy(true);
    try {
      final rawText = await extractPdfTextFromBytes(bytes);
      final parsed = InvoicePdfParser.parseText(rawText);

      if (parsed.items.isEmpty) {
        if (context.mounted) {
          showDsSnackBar(
            context,
            'Could not find line items in ${file.name}.',
            isError: true,
          );
        }
        return;
      }

      if (!context.mounted) return;
      final autoBranch =
          selectedBranch ??
          provider.matchBranchByConsignee(shop.id, parsed.consigneeText);

      final confirm = await showInvoicePreviewDialog(
        context,
        parsed: parsed,
        branches: branches,
        initialBranchId: autoBranch?.id,
      );
      if (confirm == null || !context.mounted) return;

      if (provider.isDuplicateInvoice(shop.id, confirm.invoiceNumber)) {
        showDsSnackBar(
          context,
          'Invoice ${confirm.invoiceNumber} is already uploaded!',
          isError: true,
        );
        return;
      }

      await provider.addInvoice(
        WholesaleInvoice(
          id: 'inv_${DateTime.now().microsecondsSinceEpoch}',
          shopId: shop.id,
          branchId: confirm.branchId,
          invoiceNumber: confirm.invoiceNumber,
          invoiceDate: parsed.invoiceDate,
          poNumber: parsed.poNumber,
          consigneeName: parsed.consigneeText,
          totalQty: parsed.totalQty,
          fileName: file.name,
          items: parsed.items,
          uploadedAt: DateTime.now(),
        ),
      );

      if (context.mounted) {
        showDsSnackBar(
          context,
          'Uploaded ${confirm.invoiceNumber} (${parsed.totalQty} pcs).',
        );
      }
    } catch (e) {
      if (context.mounted) {
        showDsSnackBar(context, 'PDF read failed: $e', isError: true);
      }
    } finally {
      provider.setBusy(false);
    }
  }

  static Future<void> uploadSalesFile(
    BuildContext context,
    WholesaleStockProvider provider,
    WholesaleShop shop,
    WholesaleBranch? selectedBranch,
  ) async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx', 'xls'],
    );
    if (picked.isEmpty) return;

    final file = picked.first;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return;

    provider.setBusy(true);
    try {
      final lowerName = file.name.toLowerCase();
      final csvText =
          (lowerName.endsWith('.xlsx') || lowerName.endsWith('.xls'))
          ? await convertXlsxBytesToCsv(bytes)
          : utf8.decode(bytes, allowMalformed: true);
      final parsed = SalesCsvParser.parseCsv(
        csvText,
        fallbackSiteCode: selectedBranch?.siteCodes.firstOrNull,
      );

      if (parsed.siteGroups.isEmpty) {
        if (context.mounted) {
          showDsSnackBar(
            context,
            'No valid sales rows found in ${file.name}.',
            isError: true,
          );
        }
        return;
      }

      var uploadedCount = 0;
      var skippedDup = 0;

      for (final group in parsed.siteGroups) {
        var branch = provider.findBranchBySiteCode(shop.id, group.siteCode);

        if (branch == null &&
            selectedBranch != null &&
            group.siteCode == 'default') {
          branch = selectedBranch;
        }

        if (branch == null && context.mounted) {
          final existingBranches = provider.branchesForShop(shop.id);
          final targetId = await showMapSiteCodeDialog(
            context,
            siteCode: group.siteCode,
            siteNameHint: group.siteName,
            existingBranches: existingBranches,
            onCreateBranch: (name, code) => provider.addBranch(
              shopId: shop.id,
              name: name,
              siteCodes: [code],
            ),
          );
          if (targetId == null) continue;
          await provider.linkSiteCodeToBranch(targetId, group.siteCode);
          branch = provider
              .branchesForShop(shop.id)
              .where((b) => b.id == targetId)
              .firstOrNull;
        }

        if (branch == null) continue;

        if (provider.isDuplicateReport(branch.id, parsed.fileHash)) {
          skippedDup++;
          continue;
        }

        await provider.addSalesReport(
          WholesaleSalesReport(
            id: 'rep_${DateTime.now().microsecondsSinceEpoch}_${group.siteCode}',
            shopId: shop.id,
            branchId: branch.id,
            siteCode: group.siteCode,
            fileName: file.name,
            fileHash: parsed.fileHash,
            dateRangeStart: group.dateRangeStart,
            dateRangeEnd: group.dateRangeEnd,
            totalSoldQty: group.totalSoldQty,
            items: group.items,
            uploadedAt: DateTime.now(),
          ),
        );
        uploadedCount++;
      }

      if (context.mounted) {
        if (uploadedCount > 0) {
          showDsSnackBar(
            context,
            'Uploaded sales report for $uploadedCount branch(es).',
          );
        } else if (skippedDup > 0) {
          showDsSnackBar(
            context,
            'This sales report was already uploaded!',
            isError: true,
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        showDsSnackBar(context, 'Report parse failed: $e', isError: true);
      }
    } finally {
      provider.setBusy(false);
    }
  }

  static Future<void> adjustRow(
    BuildContext context,
    WholesaleStockProvider provider,
    String shopId,
    String branchId,
    BranchStockSummaryRow row,
  ) async {
    final res = await showAdjustmentDialog(context, row: row);
    if (res == null || !context.mounted) return;

    await provider.addAdjustment(
      WholesaleAdjustment(
        id: 'adj_${DateTime.now().microsecondsSinceEpoch}',
        shopId: shopId,
        branchId: branchId,
        articleCode: row.articleCode,
        description: row.description,
        quantityDelta: res.delta,
        reason: res.reason,
        createdAt: DateTime.now(),
      ),
    );
    if (context.mounted) {
      showDsSnackBar(context, 'Stock adjusted for ${row.articleCode}.');
    }
  }

  static Future<void> exportSummaryCsv(
    String shopName,
    String branchName,
    List<BranchStockSummaryRow> rows,
  ) async {
    final buf = StringBuffer();
    buf.writeln('Article,Description,Sent,Sold,Adjustment,Balance,Status');
    for (final r in rows) {
      final desc = r.description.replaceAll('"', '""');
      buf.writeln(
        '${r.articleCode},"$desc",${r.sentQty},${r.soldQty},${r.adjustmentQty},${r.balanceQty},${r.status.name}',
      );
    }
    final safeName = '${shopName}_${branchName}_stock.csv'.replaceAll(
      RegExp(r'[^A-Za-z0-9_.-]'),
      '_',
    );
    await downloadCsvFile(safeName, buf.toString());
  }
}
