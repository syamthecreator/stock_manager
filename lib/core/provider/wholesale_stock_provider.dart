import 'package:flutter/foundation.dart';
import 'package:wholesale_stock/features/wholesale_shops/models/wholesale_stock_models.dart';
import 'package:wholesale_stock/features/wholesale_shops/services/wholesale_stock_service.dart';

enum StockSortColumn { status, article, sent, sold, balance }

enum WorkspaceSection { overview, wholesaleShops }

class WholesaleStockProvider extends ChangeNotifier {
  final WholesaleStockService _service = WholesaleStockService.instance;

  List<WholesaleShop> _shops = [];
  List<WholesaleBranch> _branches = [];
  List<WholesaleInvoice> _invoices = [];
  List<WholesaleSalesReport> _reports = [];
  List<WholesaleAdjustment> _adjustments = [];

  bool _loading = false;
  bool _initialized = false;
  bool _busy = false;

  WorkspaceSection _section = WorkspaceSection.overview;
  String? _selectedShopId;
  String? _selectedBranchId;
  int _activeTab = 0;
  String _shopSearch = '';
  String _itemSearch = '';
  StockItemStatus? _statusFilter;
  StockSortColumn _sortColumn = StockSortColumn.status;
  bool _sortAscending = true;
  bool _last30DaysOnly = false;
  bool _sidebarCollapsed = false;

  List<WholesaleShop> get shops => List.unmodifiable(_shops);
  List<WholesaleBranch> get branches => List.unmodifiable(_branches);
  List<WholesaleInvoice> get invoices => List.unmodifiable(_invoices);
  List<WholesaleSalesReport> get reports => List.unmodifiable(_reports);
  List<WholesaleAdjustment> get adjustments => List.unmodifiable(_adjustments);
  bool get loading => _loading;
  bool get busy => _busy;

  WorkspaceSection get section => _section;
  String? get selectedShopId => _selectedShopId;
  String? get selectedBranchId => _selectedBranchId;
  int get activeTab => _activeTab;
  String get shopSearch => _shopSearch;
  String get itemSearch => _itemSearch;
  StockItemStatus? get statusFilter => _statusFilter;
  StockSortColumn get sortColumn => _sortColumn;
  bool get sortAscending => _sortAscending;
  bool get last30DaysOnly => _last30DaysOnly;
  bool get sidebarCollapsed => _sidebarCollapsed;

  void toggleSidebarCollapsed() {
    _sidebarCollapsed = !_sidebarCollapsed;
    notifyListeners();
  }

  void toggleDateRangeFilter() {
    _last30DaysOnly = !_last30DaysOnly;
    notifyListeners();
  }

  WholesaleShop? get selectedShop => _selectedShopId == null
      ? null
      : _shops.where((s) => s.id == _selectedShopId).firstOrNull;

  WholesaleBranch? get selectedBranch {
    final shop = selectedShop;
    if (shop == null || _selectedBranchId == null) return null;
    return branchesForShop(shop.id)
        .where((b) => b.id == _selectedBranchId)
        .firstOrNull;
  }

  List<WholesaleShop> get filteredShops {
    final q = _shopSearch.trim().toLowerCase();
    if (q.isEmpty) return shops;
    return _shops.where((s) => s.name.toLowerCase().contains(q)).toList();
  }

  Future<void> init({bool force = false}) async {
    if (_initialized && !force) return;
    _loading = true;
    if (force) {
      notifyListeners();
    }

    final snapshot = await _service.loadAll();
    _shops = snapshot.shops;
    _branches = snapshot.branches;
    _invoices = snapshot.invoices;
    _reports = snapshot.reports;
    _adjustments = snapshot.adjustments;
    _initialized = true;
    _loading = false;
    notifyListeners();
  }

  void setBusy(bool value) {
    if (_busy == value) return;
    _busy = value;
    notifyListeners();
  }

  void selectSection(WorkspaceSection section) {
    _section = section;
    _selectedShopId = null;
    _selectedBranchId = null;
    _activeTab = 0;
    _itemSearch = '';
    _statusFilter = null;
    notifyListeners();
  }

  void selectShop(String? shopId) {
    _selectedShopId = shopId;
    _selectedBranchId = null;
    _activeTab = 0;
    _itemSearch = '';
    _statusFilter = null;
    notifyListeners();
  }

  void selectBranch(String? branchId) {
    _selectedBranchId = branchId;
    notifyListeners();
  }

  void setActiveTab(int index) {
    if (_activeTab == index) return;
    _activeTab = index;
    notifyListeners();
  }

  void setShopSearch(String value) {
    if (_shopSearch == value) return;
    _shopSearch = value;
    notifyListeners();
  }

  void setItemSearch(String value) {
    if (_itemSearch == value) return;
    _itemSearch = value;
    notifyListeners();
  }

  void setStatusFilter(StockItemStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  void toggleSort(StockSortColumn col) {
    if (_sortColumn == col) {
      _sortAscending = !_sortAscending;
    } else {
      _sortColumn = col;
      _sortAscending = true;
    }
    notifyListeners();
  }

  List<WholesaleBranch> branchesForShop(String shopId) =>
      _branches.where((b) => b.shopId == shopId).toList();

  List<WholesaleInvoice> invoicesForBranch(String branchId) =>
      _invoices.where((i) => i.branchId == branchId).toList();

  List<WholesaleInvoice> invoicesForShop(String shopId) =>
      _invoices.where((i) => i.shopId == shopId).toList();

  List<WholesaleSalesReport> reportsForBranch(String branchId) =>
      _reports.where((r) => r.branchId == branchId).toList();

  List<WholesaleSalesReport> reportsForShop(String shopId) =>
      _reports.where((r) => r.shopId == shopId).toList();

  List<WholesaleAdjustment> adjustmentsForBranch(String branchId) =>
      _adjustments.where((a) => a.branchId == branchId).toList();

  List<WholesaleAdjustment> adjustmentsForShop(String shopId) =>
      _adjustments.where((a) => a.shopId == shopId).toList();

  WholesaleBranch? findBranchBySiteCode(String shopId, String siteCode) {
    final code = siteCode.trim().toLowerCase();
    for (final b in branchesForShop(shopId)) {
      if (b.siteCodes.any((c) => c.trim().toLowerCase() == code)) {
        return b;
      }
    }
    return null;
  }

  WholesaleBranch? matchBranchByConsignee(String shopId, String consigneeText) {
    final lower = consigneeText.toLowerCase();
    if (lower.isEmpty) return null;
    for (final b in branchesForShop(shopId)) {
      if (lower.contains(b.name.toLowerCase())) return b;
      for (final kw in b.addressKeywords) {
        if (kw.trim().isNotEmpty && lower.contains(kw.trim().toLowerCase())) {
          return b;
        }
      }
    }
    return null;
  }

  bool isDuplicateInvoice(String shopId, String invoiceNumber) {
    final normalized = invoiceNumber.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return _invoices.any(
      (inv) =>
          inv.shopId == shopId &&
          inv.invoiceNumber.trim().toLowerCase() == normalized,
    );
  }

  bool isDuplicateReport(String branchId, String fileHash) {
    return _reports.any(
      (r) => r.branchId == branchId && r.fileHash == fileHash,
    );
  }

  Future<WholesaleShop> addShop(String name) async {
    final shop = WholesaleShop(
      id: 'shop_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      createdAt: DateTime.now(),
    );
    _shops = [..._shops, shop];
    await _persist();
    notifyListeners();
    return shop;
  }

  Future<void> updateShop(String shopId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final idx = _shops.indexWhere((s) => s.id == shopId);
    if (idx == -1) return;
    _shops = [..._shops]..[idx] = _shops[idx].copyWith(name: trimmed);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteShop(String shopId) async {
    _shops = _shops.where((s) => s.id != shopId).toList();
    _branches = _branches.where((b) => b.shopId != shopId).toList();
    _invoices = _invoices.where((i) => i.shopId != shopId).toList();
    _reports = _reports.where((r) => r.shopId != shopId).toList();
    _adjustments = _adjustments.where((a) => a.shopId != shopId).toList();
    if (_selectedShopId == shopId) {
      _selectedShopId = null;
      _selectedBranchId = null;
    }
    await _persist();
    notifyListeners();
  }

  Future<WholesaleBranch> addBranch({
    required String shopId,
    required String name,
    List<String> siteCodes = const [],
    List<String> addressKeywords = const [],
    int lowStockThreshold = 5,
  }) async {
    final branch = WholesaleBranch(
      id: 'branch_${DateTime.now().microsecondsSinceEpoch}',
      shopId: shopId,
      name: name.trim(),
      siteCodes: siteCodes.where((e) => e.trim().isNotEmpty).toList(),
      addressKeywords: addressKeywords
          .where((e) => e.trim().isNotEmpty)
          .toList(),
      lowStockThreshold: lowStockThreshold,
      createdAt: DateTime.now(),
    );
    _branches = [..._branches, branch];
    await _persist();
    notifyListeners();
    return branch;
  }

  Future<void> updateBranch(WholesaleBranch updated) async {
    final idx = _branches.indexWhere((b) => b.id == updated.id);
    if (idx == -1) return;
    _branches = [..._branches]..[idx] = updated;
    await _persist();
    notifyListeners();
  }

  Future<void> linkSiteCodeToBranch(String branchId, String siteCode) async {
    final trimmed = siteCode.trim();
    if (trimmed.isEmpty) return;
    final idx = _branches.indexWhere((b) => b.id == branchId);
    if (idx == -1) return;

    final existing = _branches[idx];
    if (existing.siteCodes.contains(trimmed)) return;

    _branches = [..._branches]
      ..[idx] = existing.copyWith(siteCodes: [...existing.siteCodes, trimmed]);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteBranch(String branchId) async {
    _branches = _branches.where((b) => b.id != branchId).toList();
    _invoices = _invoices.where((i) => i.branchId != branchId).toList();
    _reports = _reports.where((r) => r.branchId != branchId).toList();
    _adjustments = _adjustments.where((a) => a.branchId != branchId).toList();
    if (_selectedBranchId == branchId) {
      _selectedBranchId = null;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> addInvoice(WholesaleInvoice invoice) async {
    _invoices = [invoice, ..._invoices];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteInvoice(String invoiceId) async {
    _invoices = _invoices.where((i) => i.id != invoiceId).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> addSalesReport(WholesaleSalesReport report) async {
    _reports = [report, ..._reports];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteSalesReport(String reportId) async {
    _reports = _reports.where((r) => r.id != reportId).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> addAdjustment(WholesaleAdjustment adjustment) async {
    _adjustments = [adjustment, ..._adjustments];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteAdjustment(String adjustmentId) async {
    _adjustments = _adjustments.where((a) => a.id != adjustmentId).toList();
    await _persist();
    notifyListeners();
  }

  List<BranchStockSummaryRow> filterAndSortRows(
    List<BranchStockSummaryRow> rows,
  ) {
    final q = _itemSearch.trim().toLowerCase();
    final filtered = rows.where((row) {
      if (_statusFilter != null && row.status != _statusFilter) return false;
      if (q.isNotEmpty) {
        return row.articleCode.toLowerCase().contains(q) ||
            row.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final cmp = switch (_sortColumn) {
        StockSortColumn.status => a.status.index.compareTo(b.status.index),
        StockSortColumn.article => a.articleCode.compareTo(b.articleCode),
        StockSortColumn.sent => a.sentQty.compareTo(b.sentQty),
        StockSortColumn.sold => a.soldQty.compareTo(b.soldQty),
        StockSortColumn.balance => a.balanceQty.compareTo(b.balanceQty),
      };
      return _sortAscending ? cmp : -cmp;
    });
    return filtered;
  }

  List<BranchStockSummaryRow> computeBranchSummary(String branchId) {
    final branch = _branches.where((b) => b.id == branchId).firstOrNull;
    final threshold = branch?.lowStockThreshold ?? 5;

    return _computeSummary(
      invoices: invoicesForBranch(branchId),
      reports: reportsForBranch(branchId),
      adjustments: adjustmentsForBranch(branchId),
      lowStockThreshold: threshold,
    );
  }

  List<BranchStockSummaryRow> computeShopSummary(String shopId) {
    return _computeSummary(
      invoices: invoicesForShop(shopId),
      reports: reportsForShop(shopId),
      adjustments: adjustmentsForShop(shopId),
      lowStockThreshold: 5,
    );
  }

  List<BranchStockSummaryRow> computeGlobalSummary() {
    return _computeSummary(
      invoices: _invoices,
      reports: _reports,
      adjustments: _adjustments,
      lowStockThreshold: 5,
    );
  }

  List<BranchStockSummaryRow> _computeSummary({
    required List<WholesaleInvoice> invoices,
    required List<WholesaleSalesReport> reports,
    required List<WholesaleAdjustment> adjustments,
    required int lowStockThreshold,
  }) {
    final Map<String, _StockAcc> map = {};

    for (final inv in invoices) {
      for (final item in inv.items) {
        final acc = map.putIfAbsent(
          item.articleCode,
          () => _StockAcc(item.articleCode, item.description),
        );
        acc.sent += item.quantity;
        if (acc.description.isEmpty && item.description.isNotEmpty) {
          acc.description = item.description;
        }
      }
    }

    for (final rep in reports) {
      for (final item in rep.items) {
        final acc = map.putIfAbsent(
          item.articleCode,
          () => _StockAcc(item.articleCode, item.description),
        );
        acc.sold += item.quantity;
        if (acc.description.isEmpty && item.description.isNotEmpty) {
          acc.description = item.description;
        }
      }
    }

    for (final adj in adjustments) {
      final acc = map.putIfAbsent(
        adj.articleCode,
        () => _StockAcc(adj.articleCode, adj.description),
      );
      acc.adjustment += adj.quantityDelta;
    }

    final rows = map.values.map((acc) {
      final balance = acc.sent + acc.adjustment - acc.sold;
      final StockItemStatus status;
      if (acc.sent == 0 && acc.adjustment == 0) {
        status = StockItemStatus.previousDelivery;
      } else if (balance < 0) {
        status = StockItemStatus.mismatch;
      } else if (balance == 0) {
        status = StockItemStatus.outOfStock;
      } else if (balance <= lowStockThreshold) {
        status = StockItemStatus.lowStock;
      } else {
        status = StockItemStatus.healthy;
      }

      return BranchStockSummaryRow(
        articleCode: acc.articleCode,
        description: acc.description,
        sentQty: acc.sent,
        soldQty: acc.sold,
        adjustmentQty: acc.adjustment,
        balanceQty: balance,
        status: status,
      );
    }).toList();

    rows.sort((a, b) => a.status.index.compareTo(b.status.index));
    return rows;
  }

  Future<void> _persist() async {
    await _service.saveAll(
      WholesaleStockSnapshot(
        shops: _shops,
        branches: _branches,
        invoices: _invoices,
        reports: _reports,
        adjustments: _adjustments,
      ),
    );
  }
}

class _StockAcc {
  _StockAcc(this.articleCode, this.description);

  final String articleCode;
  String description;
  int sent = 0;
  int sold = 0;
  int adjustment = 0;
}
