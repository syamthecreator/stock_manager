import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';

class WholesaleStockSnapshot {
  const WholesaleStockSnapshot({
    required this.shops,
    required this.branches,
    required this.invoices,
    required this.reports,
    required this.adjustments,
  });

  final List<WholesaleShop> shops;
  final List<WholesaleBranch> branches;
  final List<WholesaleInvoice> invoices;
  final List<WholesaleSalesReport> reports;
  final List<WholesaleAdjustment> adjustments;

  static const empty = WholesaleStockSnapshot(
    shops: [],
    branches: [],
    invoices: [],
    reports: [],
    adjustments: [],
  );
}

class WholesaleStockService {
  WholesaleStockService._();
  static final WholesaleStockService instance = WholesaleStockService._();

  static const String _shopsKey = 'ws_shops_v1';
  static const String _branchesKey = 'ws_branches_v1';
  static const String _invoicesKey = 'ws_invoices_v1';
  static const String _reportsKey = 'ws_reports_v1';
  static const String _adjustmentsKey = 'ws_adjustments_v1';

  Future<WholesaleStockSnapshot> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    return WholesaleStockSnapshot(
      shops: _decodeList(prefs.getString(_shopsKey), WholesaleShop.fromJson),
      branches: _decodeList(
        prefs.getString(_branchesKey),
        WholesaleBranch.fromJson,
      ),
      invoices: _decodeList(
        prefs.getString(_invoicesKey),
        WholesaleInvoice.fromJson,
      ),
      reports: _decodeList(
        prefs.getString(_reportsKey),
        WholesaleSalesReport.fromJson,
      ),
      adjustments: _decodeList(
        prefs.getString(_adjustmentsKey),
        WholesaleAdjustment.fromJson,
      ),
    );
  }

  Future<void> saveAll(WholesaleStockSnapshot s) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(
        _shopsKey,
        jsonEncode(s.shops.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _branchesKey,
        jsonEncode(s.branches.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _invoicesKey,
        jsonEncode(s.invoices.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _reportsKey,
        jsonEncode(s.reports.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _adjustmentsKey,
        jsonEncode(s.adjustments.map((e) => e.toJson()).toList()),
      ),
    ]);
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
