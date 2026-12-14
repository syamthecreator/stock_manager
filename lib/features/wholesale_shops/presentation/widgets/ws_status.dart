import 'package:material_ui/material_ui.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';

import 'package:wholesale_stock/core/theme/ds_colors.dart';
import 'package:wholesale_stock/core/theme/ds_theme.dart';
import 'package:wholesale_stock/core/widgets/ds_components.dart';

/// Maps a [StockItemStatus] to its label and semantic accent.
abstract final class WsStatusStyle {
  static String label(StockItemStatus s) => switch (s) {
    StockItemStatus.previousDelivery => 'Previous Delivery',
    StockItemStatus.mismatch => 'Mismatch',
    StockItemStatus.outOfStock => 'Out of Stock',
    StockItemStatus.lowStock => 'Low Stock',
    StockItemStatus.healthy => 'Healthy',
  };

  static DsAccent accent(DsColors c, StockItemStatus s) => switch (s) {
    StockItemStatus.previousDelivery => c.violet,
    StockItemStatus.mismatch => c.danger,
    StockItemStatus.outOfStock => c.neutral,
    StockItemStatus.lowStock => c.warning,
    StockItemStatus.healthy => c.success,
  };
}

/// Pill showing a stock status.
class WsStatusPill extends StatelessWidget {
  const WsStatusPill({super.key, required this.status});

  final StockItemStatus status;

  @override
  Widget build(BuildContext context) {
    return DsPill(
      label: WsStatusStyle.label(status),
      accent: WsStatusStyle.accent(context.ds, status),
      dot: true,
    );
  }
}
