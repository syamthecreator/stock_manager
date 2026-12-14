import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:stock_manager/core/theme/app_theme.dart';
import 'package:stock_manager/core/widgets/app_animations.dart';
import 'package:stock_manager/core/widgets/app_buttons.dart';
import 'package:stock_manager/core/widgets/app_common_widgets.dart';
import 'package:stock_manager/core/provider/stock_manager_provider.dart';

import '../widgets/shop_status_badge.dart';

/// Dedicated showcase screen for all created wholesale partner shops.
/// Tapping any shop card opens that shop's branch & stock workspace.
class ShopsWorkspaceScreen extends StatelessWidget {
  const ShopsWorkspaceScreen({super.key, required this.onAddShop});

  final VoidCallback onAddShop;

  @override
  Widget build(BuildContext context) {
    final c = context.ds;
    final provider = context.watch<WholesaleStockProvider>();
    final shops = provider.filteredShops;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 700;

                final heading = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                );
                final search = SearchField(
                  hint: 'Filter shops...',
                  onChanged: provider.setShopSearch,
                );

                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [heading, const SizedBox(height: 12), search],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: heading),
                    SizedBox(width: 260, child: search),
                  ],
                );
              },
            ),
          ),
          if (provider.shops.isEmpty)
            Reveal(
              delay: 100,
              child: AppCard(
                padding: EdgeInsets.zero,
                child: EmptyState(
                  icon: RemixIcons.store_2_line,
                  accent: c.info,
                  title: 'No wholesale shops yet',
                  message: 'Add a wholesale partner (for example: Lulu, BestMart) to showcase it here and track branches, invoices, and sales.',
                  actions: [
                    PrimaryButton(
                      label: 'Add First Shop',
                      icon: RemixIcons.add_line,
                      onPressed: onAddShop,
                    ),
                  ],
                ),
              ),
            )
          else if (shops.isEmpty)
            AppCard(
              padding: EdgeInsets.zero,
              child: EmptyState(
                icon: RemixIcons.search_line,
                accent: c.neutral,
                title: 'No matching shops',
                message: 'Try a different name in the filter above.',
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 400,
                mainAxisExtent: 236,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: shops.length,
              itemBuilder: (context, index) => Reveal(
                key: ValueKey(shops[index].id),
                delay: 240 + (index.clamp(0, 8)) * 70,
                child: WsShopCard(shop: shops[index]),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
