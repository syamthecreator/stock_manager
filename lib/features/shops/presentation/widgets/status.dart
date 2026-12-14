import 'package:material_ui/material_ui.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';

import 'package:stock_manager/core/theme/app_colors.dart';
import 'package:stock_manager/core/theme/app_theme.dart';

/// Maps a [StockItemStatus] to its label and semantic accent.
abstract final class WsStatusStyle {
  static String label(StockItemStatus s) => switch (s) {
    StockItemStatus.previousDelivery => 'Previous Delivery',
    StockItemStatus.mismatch => 'Mismatch',
    StockItemStatus.outOfStock => 'Out of Stock',
    StockItemStatus.lowStock => 'Low Stock',
    StockItemStatus.healthy => 'Healthy',
  };

  static Accent accent(AppColors c, StockItemStatus s) => switch (s) {
    StockItemStatus.previousDelivery => c.violet,
    StockItemStatus.mismatch => c.danger,
    StockItemStatus.outOfStock => c.neutral,
    StockItemStatus.lowStock => c.warning,
    StockItemStatus.healthy => c.success,
  };
}

/// Minimal status indicator: a small colored dot plus label, no filled pill.
/// Keeps table rows light and lets the row height shrink.
class WsStatusPill extends StatelessWidget {
  const WsStatusPill({super.key, required this.status});

  final StockItemStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final t = context.dsText;
    final accent = WsStatusStyle.accent(c, status);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: accent.solid,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            WsStatusStyle.label(status),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: accent.solid,
            ),
          ),
        ),
      ],
    );
  }
}
