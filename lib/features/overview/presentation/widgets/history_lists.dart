import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:stock_manager/core/provider/stock_provider.dart';
import 'package:stock_manager/core/theme/app_colors.dart';
import 'package:stock_manager/core/theme/app_theme.dart';
import 'package:stock_manager/core/utils/file_download.dart';
import 'package:stock_manager/core/widgets/app_buttons.dart';
import 'package:stock_manager/core/widgets/app_common_widgets.dart';
import 'package:stock_manager/core/widgets/app_dialog.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';
import 'package:stock_manager/features/shops/services/document_export_service.dart';

String _branchName(List<Branch> branches, String branchId) =>
    branches.where((b) => b.id == branchId).firstOrNull?.name ??
    'Unknown Branch';

String _ensureExtension(String rawName, String ext) {
  final safe = rawName
      .trim()
      .replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final base = safe.isEmpty ? 'export' : safe;
  final dotExt = '.$ext';
  if (base.toLowerCase().endsWith(dotExt)) return base;
  final stripped = base.replaceFirst(RegExp(r'\.[^.]+$'), '');
  return '$stripped$dotExt';
}

/// Line items revealed when an invoice / report tile expands.
class _ItemRows extends StatelessWidget {
  const _ItemRows({required this.items});

  /// Each entry: (article code, description, quantity text)
  final List<(String, String, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return Container(
      color: c.surfaceAlt,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: c.divider),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: items[i].$1,
                            style: t.body.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: '  —  ${items[i].$2}',
                            style: t.body.copyWith(
                              fontSize: 13,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${items[i].$3} pcs', style: t.numberStrong),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.downloadTooltip,
    required this.onDownload,
    required this.deleteTooltip,
    required this.onDelete,
    required this.items,
  });

  final IconData icon;
  final Accent accent;
  final String title;
  final String subtitle;
  final String downloadTooltip;
  final VoidCallback onDownload;
  final String deleteTooltip;
  final VoidCallback onDelete;
  final List<(String, String, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: IconTile(icon: icon, accent: accent, size: 40),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: t.body.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: t.caption,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            icon: RemixIcons.download_2_line,
            tooltip: downloadTooltip,
            size: 34,
            iconSize: 17,
            bordered: false,
            color: c.textSecondary,
            onTap: onDownload,
          ),
          const SizedBox(width: 4),
          AppIconButton(
            icon: RemixIcons.delete_bin_line,
            tooltip: deleteTooltip,
            size: 34,
            iconSize: 17,
            bordered: false,
            color: c.danger.solid,
            onTap: onDelete,
          ),
        ],
      ),
      children: [_ItemRows(items: items)],
    );
  }
}

/// Uploaded invoices tab.
class InvoicesList extends StatelessWidget {
  const InvoicesList({
    super.key,
    required this.provider,
    required this.invoices,
    required this.branches,
  });

  final StockProvider provider;
  final List<Invoice> invoices;
  final List<Branch> branches;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    if (invoices.isEmpty) {
      return EmptyState(
        icon: RemixIcons.file_pdf_2_line,
        accent: c.info,
        title: 'No invoices yet',
        message: 'No invoices uploaded yet.',
      );
    }
    return ListView.separated(
      itemCount: invoices.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: c.divider),
      itemBuilder: (_, i) {
        final inv = invoices[i];
        final branchName = _branchName(branches, inv.branchId);
        return _HistoryTile(
          icon: RemixIcons.file_pdf_2_line,
          accent: c.info,
          title: '${inv.invoiceNumber}  •  $branchName',
          subtitle:
              'Date: ${inv.invoiceDate ?? '-'}  •  ${inv.items.length} items  •  Total: ${inv.totalQty} pcs',
          downloadTooltip: 'Download PDF',
          onDownload: () async {
            final bytes = await DocumentExportService.buildInvoicePdf(
              inv,
              branchName: branchName,
            );
            final fileName = _ensureExtension(
              inv.fileName ?? inv.invoiceNumber,
              'pdf',
            );
            await downloadBinaryFile(fileName, bytes, 'application/pdf');
          },
          deleteTooltip: 'Remove Invoice',
          items: [
            for (final it in inv.items)
              (it.articleCode, it.description, '${it.quantity}'),
          ],
          onDelete: () async {
            final ok = await showDsConfirmDialog(
              context,
              title: 'Remove Invoice',
              message:
                  'Remove invoice ${inv.invoiceNumber} (${inv.totalQty} pcs)?',
              confirmLabel: 'Remove',
            );
            if (ok && context.mounted) {
              await provider.deleteInvoice(inv.id);
            }
          },
        );
      },
    );
  }
}

/// Uploaded sales reports tab.
class ReportsList extends StatelessWidget {
  const ReportsList({
    super.key,
    required this.provider,
    required this.reports,
    required this.branches,
  });

  final StockProvider provider;
  final List<SalesReport> reports;
  final List<Branch> branches;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    if (reports.isEmpty) {
      return EmptyState(
        icon: RemixIcons.file_excel_2_line,
        accent: c.success,
        title: 'No sales reports yet',
        message: 'No sales reports uploaded yet.',
      );
    }
    return ListView.separated(
      itemCount: reports.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: c.divider),
      itemBuilder: (_, i) {
        final rep = reports[i];
        final branchName = _branchName(branches, rep.branchId);
        return _HistoryTile(
          icon: RemixIcons.file_excel_2_line,
          accent: c.success,
          title: '${rep.fileName}  •  $branchName',
          subtitle:
              'Site: ${rep.siteCode ?? '-'}  •  Period: ${rep.dateRangeStart ?? '-'} to ${rep.dateRangeEnd ?? '-'}  •  Net Sold: ${rep.totalSoldQty} pcs',
          downloadTooltip: 'Download XLSX',
          onDownload: () async {
            final bytes = DocumentExportService.buildSalesReportXlsx(
              rep,
              branchName: branchName,
            );
            final fileName = _ensureExtension(rep.fileName, 'xlsx');
            await downloadBinaryFile(
              fileName,
              bytes,
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            );
          },
          deleteTooltip: 'Remove Report',
          items: [
            for (final it in rep.items)
              (it.articleCode, it.description, '${it.quantity}'),
          ],
          onDelete: () async {
            final ok = await showDsConfirmDialog(
              context,
              title: 'Remove Sales Report',
              message:
                  'Remove "${rep.fileName}" for $branchName (${rep.totalSoldQty} pcs sold)?',
              confirmLabel: 'Remove',
            );
            if (ok && context.mounted) {
              await provider.deleteSalesReport(rep.id);
            }
          },
        );
      },
    );
  }
}

/// Manual stock adjustments tab.
class AdjustmentsList extends StatelessWidget {
  const AdjustmentsList({
    super.key,
    required this.provider,
    required this.adjustments,
    required this.branches,
  });

  final StockProvider provider;
  final List<Adjustment> adjustments;
  final List<Branch> branches;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    if (adjustments.isEmpty) {
      return EmptyState(
        icon: RemixIcons.equalizer_line,
        accent: c.violet,
        title: 'No adjustments yet',
        message: 'No manual adjustments recorded.',
      );
    }
    return ListView.separated(
      itemCount: adjustments.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: c.divider),
      itemBuilder: (_, i) {
        final adj = adjustments[i];
        final branchName = _branchName(branches, adj.branchId);
        final deltaStr = adj.quantityDelta > 0
            ? '+${adj.quantityDelta}'
            : '${adj.quantityDelta}';
        final positive = adj.quantityDelta > 0;
        return HoverRow(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              IconTile(
                icon: RemixIcons.equalizer_line,
                accent: c.violet,
                size: 40,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${adj.articleCode} — ${adj.description}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$branchName  •  ${adj.reason?.isNotEmpty == true ? adj.reason : 'Manual adjustment'}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Pill(
                label: '$deltaStr pcs',
                accent: positive ? c.success : c.danger,
                dense: true,
              ),
              const SizedBox(width: 6),
              AppIconButton(
                icon: RemixIcons.delete_bin_line,
                tooltip: 'Remove Adjustment',
                size: 34,
                iconSize: 17,
                bordered: false,
                color: c.danger.solid,
                onTap: () async {
                  final ok = await showDsConfirmDialog(
                    context,
                    title: 'Remove Adjustment',
                    message:
                        'Revert adjustment ($deltaStr pcs) for ${adj.articleCode}?',
                    confirmLabel: 'Remove',
                  );
                  if (ok && context.mounted) {
                    await provider.deleteAdjustment(adj.id);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
