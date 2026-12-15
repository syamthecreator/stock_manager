import 'package:flutter/foundation.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';
import 'package:stock_manager/features/shops/services/stock_manager_service.dart';

enum StockSortColumn { status, article, sent, sold, balance }

enum WorkspaceSection { overview, shops }

class StockProvider extends ChangeNotifier {
  final StockService _service = StockService.instance;

  List<Shop> _shops = [];
  List<Branch> _branches = [];
  List<Invoice> _invoices = [];
  List<SalesReport> _reports = [];
  List<Adjustment> _adjustments = [];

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

  List<Shop> get shops => List.unmodifiable(_shops);
  List<Branch> get branches => List.unmodifiable(_branches);
  List<Invoice> get invoices => List.unmodifiable(_invoices);
  List<SalesReport> get reports => List.unmodifiable(_reports);
  List<Adjustment> get adjustments => List.unmodifiable(_adjustments);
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

  Shop? get selectedShop => _selectedShopId == null
      ? null
      : _shops.where((s) => s.id == _selectedShopId).firstOrNull;

  Branch? get selectedBranch {
    final shop = selectedShop;
    if (shop == null || _selectedBranchId == null) return null;
    return branchesForShop(shop.id)
        .where((b) => b.id == _selectedBranchId)
        .firstOrNull;
  }

  List<Shop> get filteredShops {
    final query = _shopSearch.trim().toLowerCase();
    if (query.isEmpty) return shops;
    return _shops.where((s) => s.name.toLowerCase().contains(query)).toList();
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

  void toggleSort(StockSortColumn column) {
    if (_sortColumn == column) {
      _sortAscending = !_sortAscending;
    } else {
      _sortColumn = column;
      _sortAscending = true;
    }
    notifyListeners();
  }

  List<Branch> branchesForShop(String shopId) =>
      _branches.where((b) => b.shopId == shopId).toList();

  List<Invoice> invoicesForBranch(String branchId) =>
      _invoices.where((i) => i.branchId == branchId).toList();

  List<Invoice> invoicesForShop(String shopId) =>
      _invoices.where((i) => i.shopId == shopId).toList();

  List<SalesReport> reportsForBranch(String branchId) =>
      _reports.where((r) => r.branchId == branchId).toList();

  List<SalesReport> reportsForShop(String shopId) =>
      _reports.where((r) => r.shopId == shopId).toList();

  List<Adjustment> adjustmentsForBranch(String branchId) =>
      _adjustments.where((a) => a.branchId == branchId).toList();

  List<Adjustment> adjustmentsForShop(String shopId) =>
      _adjustments.where((a) => a.shopId == shopId).toList();

  Branch? findBranchBySiteCode(String shopId, String siteCode) {
    final code = siteCode.trim().toLowerCase();
    if (code.isEmpty || code == 'default') return null;
    for (final branch in branchesForShop(shopId)) {
      if (branch.siteCodes.any((c) => c.trim().toLowerCase() == code)) {
        return branch;
      }
    }
    return null;
  }

  Branch? matchBranchByConsignee(String shopId, String consigneeText) {
    final lower = consigneeText.toLowerCase();
    if (lower.isEmpty) return null;
    for (final branch in branchesForShop(shopId)) {
      if (lower.contains(branch.name.toLowerCase())) return branch;
      for (final keyword in branch.addressKeywords) {
        if (keyword.trim().isNotEmpty &&
            lower.contains(keyword.trim().toLowerCase())) {
          return branch;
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

  Future<Shop> addShop(String name) async {
    final shop = Shop(
      id: 'shop_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      createdAt: DateTime.now(),
    );
    _shops = [..._shops, shop];
    await Future.wait([_persist(), _service.upsertShop(shop)]);
    notifyListeners();
    return shop;
  }

  Future<void> updateShop(String shopId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final index = _shops.indexWhere((s) => s.id == shopId);
    if (index == -1) return;
    final updated = _shops[index].copyWith(name: trimmed);
    _shops = [..._shops]..[index] = updated;
    await Future.wait([_persist(), _service.upsertShop(updated)]);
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
    await Future.wait([_persist(), _service.deleteShop(shopId)]);
    notifyListeners();
  }

  Future<Branch> addBranch({
    required String shopId,
    required String name,
    List<String> siteCodes = const [],
    List<String> addressKeywords = const [],
    int lowStockThreshold = 5,
  }) async {
    final branch = Branch(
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
    await Future.wait([_persist(), _service.upsertBranch(branch)]);
    notifyListeners();
    return branch;
  }

  Future<void> updateBranch(Branch updated) async {
    final index = _branches.indexWhere((b) => b.id == updated.id);
    if (index == -1) return;
    _branches = [..._branches]..[index] = updated;
    await Future.wait([_persist(), _service.upsertBranch(updated)]);
    notifyListeners();
  }

  Future<void> linkSiteCodeToBranch(String branchId, String siteCode) async {
    final trimmed = siteCode.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'default') return;
    final index = _branches.indexWhere((b) => b.id == branchId);
    if (index == -1) return;

    final existing = _branches[index];
    if (existing.siteCodes.contains(trimmed)) return;

    final updated = existing.copyWith(
      siteCodes: [...existing.siteCodes, trimmed],
    );
    _branches = [..._branches]..[index] = updated;
    await Future.wait([_persist(), _service.upsertBranch(updated)]);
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
    await Future.wait([_persist(), _service.deleteBranch(branchId)]);
    notifyListeners();
  }

  Future<void> addInvoice(Invoice invoice) async {
    _invoices = [invoice, ..._invoices];
    await Future.wait([_persist(), _service.upsertInvoice(invoice)]);
    notifyListeners();
  }

  Future<void> deleteInvoice(String invoiceId) async {
    _invoices = _invoices.where((i) => i.id != invoiceId).toList();
    await Future.wait([_persist(), _service.deleteInvoice(invoiceId)]);
    notifyListeners();
  }

  Future<void> addSalesReport(SalesReport report) async {
    _reports = [report, ..._reports];
    await Future.wait([_persist(), _service.upsertSalesReport(report)]);
    notifyListeners();
  }

  Future<void> deleteSalesReport(String reportId) async {
    _reports = _reports.where((r) => r.id != reportId).toList();
    await Future.wait([_persist(), _service.deleteSalesReport(reportId)]);
    notifyListeners();
  }

  Future<void> addAdjustment(Adjustment adjustment) async {
    _adjustments = [adjustment, ..._adjustments];
    await Future.wait([_persist(), _service.upsertAdjustment(adjustment)]);
    notifyListeners();
  }

  Future<void> deleteAdjustment(String adjustmentId) async {
    _adjustments = _adjustments.where((a) => a.id != adjustmentId).toList();
    await Future.wait([_persist(), _service.deleteAdjustment(adjustmentId)]);
    notifyListeners();
  }

  List<BranchStockSummaryRow> filterAndSortRows(
    List<BranchStockSummaryRow> rows,
  ) {
    final query = _itemSearch.trim().toLowerCase();
    final filtered = rows.where((row) {
      if (_statusFilter != null && row.status != _statusFilter) return false;
      if (query.isNotEmpty) {
        return row.articleCode.toLowerCase().contains(query) ||
            row.description.toLowerCase().contains(query);
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final comparison = switch (_sortColumn) {
        StockSortColumn.status => a.status.index.compareTo(b.status.index),
        StockSortColumn.article => a.articleCode.compareTo(b.articleCode),
        StockSortColumn.sent => a.sentQty.compareTo(b.sentQty),
        StockSortColumn.sold => a.soldQty.compareTo(b.soldQty),
        StockSortColumn.balance => a.balanceQty.compareTo(b.balanceQty),
      };
      return _sortAscending ? comparison : -comparison;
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
    required List<Invoice> invoices,
    required List<SalesReport> reports,
    required List<Adjustment> adjustments,
    required int lowStockThreshold,
  }) {
    final Map<String, _StockAccumulator> summaryMap = {};

    for (final invoice in invoices) {
      for (final item in invoice.items) {
        final accumulator = summaryMap.putIfAbsent(
          item.articleCode,
          () => _StockAccumulator(item.articleCode, item.description),
        );
        accumulator.sent += item.quantity;
        if (accumulator.description.isEmpty && item.description.isNotEmpty) {
          accumulator.description = item.description;
        }
      }
    }

    for (final report in reports) {
      for (final item in report.items) {
        final accumulator = summaryMap.putIfAbsent(
          item.articleCode,
          () => _StockAccumulator(item.articleCode, item.description),
        );
        accumulator.sold += item.quantity;
        if (accumulator.description.isEmpty && item.description.isNotEmpty) {
          accumulator.description = item.description;
        }
      }
    }

    for (final adjustment in adjustments) {
      final accumulator = summaryMap.putIfAbsent(
        adjustment.articleCode,
        () => _StockAccumulator(adjustment.articleCode, adjustment.description),
      );
      accumulator.adjustment += adjustment.quantityDelta;
    }

    final rows = summaryMap.values.map((acc) {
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

class _StockAccumulator {
  _StockAccumulator(this.articleCode, this.description);

  final String articleCode;
  String description;
  int sent = 0;
  int sold = 0;
  int adjustment = 0;
}
