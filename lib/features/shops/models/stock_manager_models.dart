enum StockItemStatus {
  healthy,
  lowStock,
  outOfStock,
  mismatch,
  previousDelivery,
}

class WholesaleShop {
  const WholesaleShop({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  final String id;
  final String name;
  final DateTime createdAt;

  WholesaleShop copyWith({String? name}) => WholesaleShop(
        id: id,
        name: name ?? this.name,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'created_at': createdAt.toIso8601String(),
      };

  factory WholesaleShop.fromJson(Map<String, dynamic> json) => WholesaleShop(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? '',
        createdAt:
            DateTime.tryParse((json['created_at'] as String?) ?? '') ??
                DateTime.now(),
      );
}

class WholesaleBranch {
  const WholesaleBranch({
    required this.id,
    required this.shopId,
    required this.name,
    this.siteCodes = const [],
    this.addressKeywords = const [],
    this.lowStockThreshold = 5,
    required this.createdAt,
  });

  final String id;
  final String shopId;
  final String name;
  final List<String> siteCodes;
  final List<String> addressKeywords;
  final int lowStockThreshold;
  final DateTime createdAt;

  WholesaleBranch copyWith({
    String? name,
    List<String>? siteCodes,
    List<String>? addressKeywords,
    int? lowStockThreshold,
  }) {
    return WholesaleBranch(
      id: id,
      shopId: shopId,
      name: name ?? this.name,
      siteCodes: siteCodes ?? this.siteCodes,
      addressKeywords: addressKeywords ?? this.addressKeywords,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop_id': shopId,
        'name': name,
        'site_codes': siteCodes,
        'address_keywords': addressKeywords,
        'low_stock_threshold': lowStockThreshold,
        'created_at': createdAt.toIso8601String(),
      };

  factory WholesaleBranch.fromJson(Map<String, dynamic> json) =>
      WholesaleBranch(
        id: json['id'] as String,
        shopId: json['shop_id'] as String,
        name: (json['name'] as String?) ?? '',
        siteCodes: (json['site_codes'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        addressKeywords: (json['address_keywords'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        lowStockThreshold: (json['low_stock_threshold'] as num?)?.toInt() ?? 5,
        createdAt:
            DateTime.tryParse((json['created_at'] as String?) ?? '') ??
                DateTime.now(),
      );
}

class WholesaleLineItem {
  const WholesaleLineItem({
    required this.articleCode,
    required this.description,
    required this.quantity,
  });

  final String articleCode;
  final String description;
  final int quantity;

  Map<String, dynamic> toJson() => {
        'article_code': articleCode,
        'description': description,
        'quantity': quantity,
      };

  factory WholesaleLineItem.fromJson(Map<String, dynamic> json) =>
      WholesaleLineItem(
        articleCode: (json['article_code'] as String?) ?? '',
        description: (json['description'] as String?) ?? '',
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      );
}

class WholesaleInvoice {
  const WholesaleInvoice({
    required this.id,
    required this.shopId,
    required this.branchId,
    required this.invoiceNumber,
    this.invoiceDate,
    this.poNumber,
    this.consigneeName,
    required this.totalQty,
    this.fileName,
    required this.items,
    required this.uploadedAt,
  });

  final String id;
  final String shopId;
  final String branchId;
  final String invoiceNumber;
  final String? invoiceDate;
  final String? poNumber;
  final String? consigneeName;
  final int totalQty;
  final String? fileName;
  final List<WholesaleLineItem> items;
  final DateTime uploadedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop_id': shopId,
        'branch_id': branchId,
        'invoice_number': invoiceNumber,
        'invoice_date': invoiceDate,
        'po_number': poNumber,
        'consignee_name': consigneeName,
        'total_qty': totalQty,
        'file_name': fileName,
        'items': items.map((e) => e.toJson()).toList(),
        'uploaded_at': uploadedAt.toIso8601String(),
      };

  factory WholesaleInvoice.fromJson(Map<String, dynamic> json) =>
      WholesaleInvoice(
        id: json['id'] as String,
        shopId: json['shop_id'] as String,
        branchId: json['branch_id'] as String,
        invoiceNumber: (json['invoice_number'] as String?) ?? '',
        invoiceDate: json['invoice_date'] as String?,
        poNumber: json['po_number'] as String?,
        consigneeName: json['consignee_name'] as String?,
        totalQty: (json['total_qty'] as num?)?.toInt() ?? 0,
        fileName: json['file_name'] as String?,
        items: (json['items'] as List<dynamic>?)
                ?.map((e) => WholesaleLineItem.fromJson(
                    Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
        uploadedAt:
            DateTime.tryParse((json['uploaded_at'] as String?) ?? '') ??
                DateTime.now(),
      );
}

class WholesaleSalesReport {
  const WholesaleSalesReport({
    required this.id,
    required this.shopId,
    required this.branchId,
    this.siteCode,
    required this.fileName,
    required this.fileHash,
    this.dateRangeStart,
    this.dateRangeEnd,
    required this.totalSoldQty,
    required this.items,
    required this.uploadedAt,
  });

  final String id;
  final String shopId;
  final String branchId;
  final String? siteCode;
  final String fileName;
  final String fileHash;
  final String? dateRangeStart;
  final String? dateRangeEnd;
  final int totalSoldQty;
  final List<WholesaleLineItem> items;
  final DateTime uploadedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop_id': shopId,
        'branch_id': branchId,
        'site_code': siteCode,
        'file_name': fileName,
        'file_hash': fileHash,
        'date_range_start': dateRangeStart,
        'date_range_end': dateRangeEnd,
        'total_sold_qty': totalSoldQty,
        'items': items.map((e) => e.toJson()).toList(),
        'uploaded_at': uploadedAt.toIso8601String(),
      };

  factory WholesaleSalesReport.fromJson(Map<String, dynamic> json) =>
      WholesaleSalesReport(
        id: json['id'] as String,
        shopId: json['shop_id'] as String,
        branchId: json['branch_id'] as String,
        siteCode: json['site_code'] as String?,
        fileName: (json['file_name'] as String?) ?? '',
        fileHash: (json['file_hash'] as String?) ?? '',
        dateRangeStart: json['date_range_start'] as String?,
        dateRangeEnd: json['date_range_end'] as String?,
        totalSoldQty: (json['total_sold_qty'] as num?)?.toInt() ?? 0,
        items: (json['items'] as List<dynamic>?)
                ?.map((e) => WholesaleLineItem.fromJson(
                    Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
        uploadedAt:
            DateTime.tryParse((json['uploaded_at'] as String?) ?? '') ??
                DateTime.now(),
      );
}

class WholesaleAdjustment {
  const WholesaleAdjustment({
    required this.id,
    required this.shopId,
    required this.branchId,
    required this.articleCode,
    required this.description,
    required this.quantityDelta,
    this.reason,
    required this.createdAt,
  });

  final String id;
  final String shopId;
  final String branchId;
  final String articleCode;
  final String description;
  final int quantityDelta;
  final String? reason;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop_id': shopId,
        'branch_id': branchId,
        'article_code': articleCode,
        'description': description,
        'quantity_delta': quantityDelta,
        'reason': reason,
        'created_at': createdAt.toIso8601String(),
      };

  factory WholesaleAdjustment.fromJson(Map<String, dynamic> json) =>
      WholesaleAdjustment(
        id: json['id'] as String,
        shopId: json['shop_id'] as String,
        branchId: json['branch_id'] as String,
        articleCode: (json['article_code'] as String?) ?? '',
        description: (json['description'] as String?) ?? '',
        quantityDelta: (json['quantity_delta'] as num?)?.toInt() ?? 0,
        reason: json['reason'] as String?,
        createdAt:
            DateTime.tryParse((json['created_at'] as String?) ?? '') ??
                DateTime.now(),
      );
}

class BranchStockSummaryRow {
  const BranchStockSummaryRow({
    required this.articleCode,
    required this.description,
    required this.sentQty,
    required this.soldQty,
    required this.adjustmentQty,
    required this.balanceQty,
    required this.status,
  });

  final String articleCode;
  final String description;
  final int sentQty;
  final int soldQty;
  final int adjustmentQty;
  final int balanceQty;
  final StockItemStatus status;
}

/// Aggregated stock totals separating invoiced items from previous-delivery
/// sales so previous deliveries never make invoiced balance look negative.
class StockMetrics {
  const StockMetrics({
    required this.sent,
    required this.invoicedSold,
    required this.previousDeliverySold,
    required this.previousDeliveryCount,
    required this.invoicedBalance,
    required this.invoicedSkuCount,
  });

  factory StockMetrics.fromRows(List<BranchStockSummaryRow> rows) {
    var sent = 0;
    var invoicedSold = 0;
    var prevSold = 0;
    var prevCount = 0;
    var invoicedBal = 0;
    var invoicedSkus = 0;

    for (final r in rows) {
      sent += r.sentQty;
      if (r.status == StockItemStatus.previousDelivery) {
        prevSold += r.soldQty;
        prevCount++;
      } else {
        invoicedSold += r.soldQty;
        invoicedBal += r.balanceQty;
        invoicedSkus++;
      }
    }

    return StockMetrics(
      sent: sent,
      invoicedSold: invoicedSold,
      previousDeliverySold: prevSold,
      previousDeliveryCount: prevCount,
      invoicedBalance: invoicedBal,
      invoicedSkuCount: invoicedSkus,
    );
  }

  final int sent;
  final int invoicedSold;
  final int previousDeliverySold;
  final int previousDeliveryCount;
  final int invoicedBalance;
  final int invoicedSkuCount;

  int get totalSold => invoicedSold + previousDeliverySold;
  double get sellThroughRatio =>
      sent > 0 ? (invoicedSold / sent).clamp(0.0, 1.0) : 0.0;
  int get sellThroughPercent =>
      sent > 0 ? ((invoicedSold / sent) * 100).round() : 0;
}
