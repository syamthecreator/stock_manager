import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';
import 'package:wholesale_stock/core/provider/wholesale_stock_provider.dart';

import 'package:wholesale_stock/core/theme/ds_theme.dart';
import 'package:wholesale_stock/core/theme/ds_tokens.dart';
import 'package:wholesale_stock/core/widgets/ds_buttons.dart';
import 'package:wholesale_stock/core/widgets/ds_components.dart';

import '../../../wholesale_shops/presentation/widgets/ws_status.dart';

/// Sortable stock balance table. Scrolls horizontally on narrow screens while
/// keeping a fixed header and a vertically scrolling body.
class WsStockTable extends StatelessWidget {
  const WsStockTable({
    super.key,
    required this.selectedBranch,
    required this.rows,
    required this.onAdjust,
  });

  final WholesaleBranch? selectedBranch;
  final List<BranchStockSummaryRow> rows;
  final void Function(BranchStockSummaryRow row) onAdjust;

  static const double _minWidth = 880;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final provider = context.watch<WholesaleStockProvider>();

    if (rows.isEmpty) {
      final filtered =
          provider.itemSearch.isNotEmpty || provider.statusFilter != null;
      return DsEmptyState(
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      child: Row(
        children: [
          _SortHeader(
            label: 'ARTICLE',
            column: StockSortColumn.article,
            flex: 2,
            provider: provider,
          ),
          Expanded(flex: 4, child: Text('PRODUCT DESCRIPTION', style: t.label)),
          _SortHeader(
            label: 'SENT',
            column: StockSortColumn.sent,
            flex: 1,
            alignRight: true,
            provider: provider,
          ),
          _SortHeader(
            label: 'SOLD',
            column: StockSortColumn.sold,
            flex: 1,
            alignRight: true,
            provider: provider,
          ),
          Expanded(
            flex: 1,
            child: Text('ADJ', textAlign: TextAlign.right, style: t.label),
          ),
          _SortHeader(
            label: 'BALANCE',
            column: StockSortColumn.balance,
            flex: 1,
            alignRight: true,
            provider: provider,
          ),
          const SizedBox(width: 20),
          _SortHeader(
            label: 'STATUS',
            column: StockSortColumn.status,
            flex: 2,
            provider: provider,
          ),
          SizedBox(
            width: 88,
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

    return DsHoverRow(
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              row.articleCode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              row.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.body.copyWith(color: c.textSecondary),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.sentQty}',
              textAlign: TextAlign.right,
              style: t.number,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.soldQty}',
              textAlign: TextAlign.right,
              style: t.number,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              adjText,
              textAlign: TextAlign.right,
              style: t.number.copyWith(color: adjColor),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              row.status == StockItemStatus.previousDelivery
                  ? '—'
                  : '${row.balanceQty}',
              textAlign: TextAlign.right,
              style: t.numberStrong.copyWith(
                color: row.status == StockItemStatus.previousDelivery
                    ? c.textMuted
                    : (row.balanceQty < 0 ? c.danger.solid : c.textPrimary),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: WsStatusPill(status: row.status),
            ),
          ),
          SizedBox(
            width: 88,
            child: Align(
              alignment: Alignment.centerRight,
              child: selectedBranch == null
                  ? Text('All', style: t.caption)
                  : DsSoftButton(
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

class _SortHeader extends StatelessWidget {
  const _SortHeader({
    required this.label,
    required this.column,
    required this.flex,
    required this.provider,
    this.alignRight = false,
  });

  final String label;
  final StockSortColumn column;
  final int flex;
  final bool alignRight;
  final WholesaleStockProvider provider;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final active = provider.sortColumn == column;
    return Expanded(
      flex: flex,
      child: InkWell(
        onTap: () => provider.toggleSort(column),
        borderRadius: BorderRadius.circular(DsRadius.sm),
        child: Row(
          mainAxisAlignment: alignRight
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            Text(
              label,
              style: t.label.copyWith(color: active ? c.primary : c.textMuted),
            ),
            AnimatedSwitcher(
              duration: DsMotion.fast,
              child: active
                  ? Padding(
                      key: ValueKey(provider.sortAscending),
                      padding: const EdgeInsets.only(left: 2),
                      child: Icon(
                        provider.sortAscending
                            ? RemixIcons.arrow_up_s_fill
                            : RemixIcons.arrow_down_s_fill,
                        size: 15,
                        color: c.primary,
                      ),
                    )
                  : const SizedBox(key: ValueKey('none'), width: 0),
            ),
          ],
        ),
      ),
    );
  }
}
