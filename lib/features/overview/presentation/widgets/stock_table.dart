import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';
import 'package:stock_manager/core/provider/stock_manager_provider.dart';

import 'package:stock_manager/core/theme/app_theme.dart';
import 'package:stock_manager/core/theme/design_tokens.dart';
import 'package:stock_manager/core/widgets/app_buttons.dart';
import 'package:stock_manager/core/widgets/app_common_widgets.dart';

import '../../../shops/presentation/widgets/status.dart';

/// Sortable stock balance table. Scrolls horizontally on narrow screens while
/// keeping a fixed header and a vertically scrolling body.
///
/// Every column uses a flex value shared by header and rows, so extra width is
/// distributed proportionally and columns always line up. Below [_minWidth]
/// the table scrolls horizontally instead of squeezing.
class StockTable extends StatelessWidget {
  const StockTable({
    super.key,
    required this.selectedBranch,
    required this.rows,
    required this.onAdjust,
  });

  final WholesaleBranch? selectedBranch;
  final List<BranchStockSummaryRow> rows;
  final void Function(BranchStockSummaryRow row) onAdjust;

  // Proportional column layout shared by header and rows.
  static const int _fArticle = 20;
  static const int _fDesc = 44;
  static const int _fNumber = 12;
  static const int _fStatus = 18;
  static const int _fAction = 14;

  static const double _hPad = 20;
  static const double _minWidth = 980;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final provider = context.watch<WholesaleStockProvider>();

    if (rows.isEmpty) {
      final filtered =
          provider.itemSearch.isNotEmpty || provider.statusFilter != null;
      return EmptyState(
        icon: filtered ? RemixIcons.search_line : RemixIcons.stack_line,
        accent: filtered ? c.neutral : c.info,
        title: filtered ? 'No matching items' : 'No stock items yet',
        message: filtered ? 'No items match the current search or filter.' : 'No stock items yet. Upload an Invoice (PDF) or Sales Report (CSV / XLSX) above.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth < _minWidth
            ? _minWidth
            : constraints.maxWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                _header(context, provider),
                Divider(height: 1, color: c.divider),
                Expanded(
                  child: ListView.separated(
                    itemCount: rows.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: c.divider),
                    itemBuilder: (_, i) => _row(context, rows[i]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, WholesaleStockProvider provider) {
    final c = context.ds;
    final t = context.dsText;
    return Container(
      color: c.surfaceAlt,
      padding: const EdgeInsets.symmetric(horizontal: _hPad, vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: _fArticle,
            child: _SortHeader(
              label: 'ARTICLE',
              column: StockSortColumn.article,
              provider: provider,
            ),
          ),
          Expanded(
            flex: _fDesc,
            child: Text('PRODUCT DESCRIPTION', style: t.label),
          ),
          Expanded(
            flex: _fNumber,
            child: _SortHeader(
              label: 'SENT',
              column: StockSortColumn.sent,
              align: MainAxisAlignment.center,
              provider: provider,
            ),
          ),
          Expanded(
            flex: _fNumber,
            child: _SortHeader(
              label: 'SOLD',
              column: StockSortColumn.sold,
              align: MainAxisAlignment.center,
              provider: provider,
            ),
          ),
          Expanded(
            flex: _fNumber,
            child: Text('ADJ', textAlign: TextAlign.center, style: t.label),
          ),
          Expanded(
            flex: _fNumber,
            child: _SortHeader(
              label: 'BALANCE',
              column: StockSortColumn.balance,
              align: MainAxisAlignment.center,
              provider: provider,
            ),
          ),
          Expanded(
            flex: _fStatus,
            child: Padding(
              padding: const EdgeInsets.only(left: 24),
              child: _SortHeader(
                label: 'STATUS',
                column: StockSortColumn.status,
                provider: provider,
              ),
            ),
          ),
          Expanded(
            flex: _fAction,
            child: Text('ACTION', textAlign: TextAlign.right, style: t.label),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, BranchStockSummaryRow row) {
    final c = context.ds;
    final t = context.dsText;
    final adj = row.adjustmentQty;
    final adjText = adj == 0 ? '0' : (adj > 0 ? '+$adj' : '$adj');
    final adjColor = adj == 0
        ? c.textMuted
        : (adj > 0 ? c.success.onSoft : c.danger.solid);
    final isPrev = row.status == StockItemStatus.previousDelivery;

    return HoverRow(
      child: Row(
        children: [
          Expanded(
            flex: _fArticle,
            child: Text(
              row.articleCode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            flex: _fDesc,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                row.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.body.copyWith(color: c.textSecondary),
              ),
            ),
          ),
          Expanded(
            flex: _fNumber,
            child: Text(
              '${row.sentQty}',
              textAlign: TextAlign.center,
              style: t.number,
            ),
          ),
          Expanded(
            flex: _fNumber,
            child: Text(
              '${row.soldQty}',
              textAlign: TextAlign.center,
              style: t.number,
            ),
          ),
          Expanded(
            flex: _fNumber,
            child: Text(
              adjText,
              textAlign: TextAlign.center,
              style: t.number.copyWith(color: adjColor),
            ),
          ),
          Expanded(
            flex: _fNumber,
            child: Text(
              isPrev ? '—' : '${row.balanceQty}',
              textAlign: TextAlign.center,
              style: t.numberStrong.copyWith(
                color: isPrev
                    ? c.textMuted
                    : (row.balanceQty < 0 ? c.danger.solid : c.textPrimary),
              ),
            ),
          ),
          Expanded(
            flex: _fStatus,
            child: Padding(
              padding: const EdgeInsets.only(left: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: WsStatusPill(status: row.status),
              ),
            ),
          ),
          Expanded(
            flex: _fAction,
            child: Align(
              alignment: Alignment.centerRight,
              child: selectedBranch == null
                  ? Text('All', style: t.caption)
                  : SoftButton(
                      label: 'Adjust',
                      compact: true,
                      onPressed: () => onAdjust(row),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sortable column header. The sort arrow is placed so the label stays
/// aligned with the cells below whether or not the column is the active sort.
class _SortHeader extends StatelessWidget {
  const _SortHeader({
    required this.label,
    required this.column,
    required this.provider,
    this.align = MainAxisAlignment.start,
  });

  final String label;
  final StockSortColumn column;
  final MainAxisAlignment align;
  final WholesaleStockProvider provider;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final active = provider.sortColumn == column;
    final centered = align == MainAxisAlignment.center;

    final text = Text(
      label,
      style: t.label.copyWith(color: active ? c.primary : c.textMuted),
    );

    // For centered headers the arrow is overlaid so it never shifts the label.
    final arrow = AnimatedSwitcher(
      duration: DsMotion.fast,
      child: active
          ? Icon(
              provider.sortAscending
                  ? RemixIcons.arrow_up_s_fill
                  : RemixIcons.arrow_down_s_fill,
              key: ValueKey(provider.sortAscending),
              size: 15,
              color: c.primary,
            )
          : const SizedBox(key: ValueKey('none'), width: 0),
    );

    return InkWell(
      onTap: () => provider.toggleSort(column),
      borderRadius: BorderRadius.circular(DsRadius.sm),
      child: centered
          ? Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                text,
                Positioned(left: 0, right: 0, child: const SizedBox.shrink()),
                Align(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(opacity: 0, child: text),
                      arrow,
                    ],
                  ),
                ),
              ],
            )
          : Row(mainAxisAlignment: align, children: [text, arrow]),
    );
  }
}
