import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WholesaleStockSnapshot {
  const WholesaleStockSnapshot({
    required this.shops,
    required this.branches,
    required this.invoices,
    required this.reports,
    required this.adjustments,
  });

  final List<Shop> shops;
  final List<Branch> branches;
  final List<Invoice> invoices;
  final List<SalesReport> reports;
  final List<Adjustment> adjustments;

  bool get isEmpty =>
      shops.isEmpty &&
      branches.isEmpty &&
      invoices.isEmpty &&
      reports.isEmpty &&
      adjustments.isEmpty;

  static const empty = WholesaleStockSnapshot(
    shops: [],
    branches: [],
    invoices: [],
    reports: [],
    adjustments: [],
  );
}

class StockService {
  StockService._();
  static final StockService instance = StockService._();

  static const String _shopsKey = 'ws_shops_v1';
  static const String _branchesKey = 'ws_branches_v1';
  static const String _invoicesKey = 'ws_invoices_v1';
  static const String _reportsKey = 'ws_reports_v1';
  static const String _adjustmentsKey = 'ws_adjustments_v1';

  static const String _shopsTable = 'shops';
  static const String _branchesTable = 'branches';
  static const String _invoicesTable = 'invoices';
  static const String _reportsTable = 'sales_reports';
  static const String _adjustmentsTable = 'adjustments';

  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Future<WholesaleStockSnapshot> loadAll() async {
    final local = await _loadLocal();
    final client = _client;
    if (client == null) return local;

    try {
      final results = await Future.wait([
        client.from(_shopsTable).select().order('created_at', ascending: true),
        client
            .from(_branchesTable)
            .select()
            .order('created_at', ascending: true),
        client
            .from(_invoicesTable)
            .select()
            .order('uploaded_at', ascending: false),
        client
            .from(_reportsTable)
            .select()
            .order('uploaded_at', ascending: false),
        client
            .from(_adjustmentsTable)
            .select()
            .order('created_at', ascending: false),
      ]);

      final remote = WholesaleStockSnapshot(
        shops: _mapRows(results[0], Shop.fromJson),
        branches: _mapRows(results[1], Branch.fromJson),
        invoices: _mapRows(results[2], Invoice.fromJson),
        reports: _mapRows(results[3], SalesReport.fromJson),
        adjustments: _mapRows(results[4], Adjustment.fromJson),
      );

      // One-time migration: if Supabase is empty and local cache has data, push local data up.
      if (remote.isEmpty && !local.isEmpty) {
        await _pushSnapshotToSupabase(client, local);
        return local;
      }

      await saveAll(remote);
      return remote;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Supabase loadAll failed, using local cache: $e');
      }
      return local;
    }
  }

  Future<WholesaleStockSnapshot> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    return WholesaleStockSnapshot(
      shops: _decodeList(prefs.getString(_shopsKey), Shop.fromJson),
      branches: _decodeList(prefs.getString(_branchesKey), Branch.fromJson),
      invoices: _decodeList(prefs.getString(_invoicesKey), Invoice.fromJson),
      reports: _decodeList(prefs.getString(_reportsKey), SalesReport.fromJson),
      adjustments: _decodeList(
        prefs.getString(_adjustmentsKey),
        Adjustment.fromJson,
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

  Future<void> upsertShop(Shop shop) =>
      _runSupabase(() => _client!.from(_shopsTable).upsert(shop.toJson()));

  Future<void> deleteShop(String shopId) => _runSupabase(
    () => _client!.from(_shopsTable).delete().eq('id', shopId),
  );

  Future<void> upsertBranch(Branch branch) =>
      _runSupabase(() => _client!.from(_branchesTable).upsert(branch.toJson()));

  Future<void> deleteBranch(String branchId) => _runSupabase(
    () => _client!.from(_branchesTable).delete().eq('id', branchId),
  );

  Future<void> upsertInvoice(Invoice invoice) => _runSupabase(
    () => _client!.from(_invoicesTable).upsert(invoice.toJson()),
  );

  Future<void> deleteInvoice(String invoiceId) => _runSupabase(
    () => _client!.from(_invoicesTable).delete().eq('id', invoiceId),
  );

  Future<void> upsertSalesReport(SalesReport report) =>
      _runSupabase(() => _client!.from(_reportsTable).upsert(report.toJson()));

  Future<void> deleteSalesReport(String reportId) => _runSupabase(
    () => _client!.from(_reportsTable).delete().eq('id', reportId),
  );

  Future<void> upsertAdjustment(Adjustment adjustment) => _runSupabase(
    () => _client!.from(_adjustmentsTable).upsert(adjustment.toJson()),
  );

  Future<void> deleteAdjustment(String adjustmentId) => _runSupabase(
    () => _client!.from(_adjustmentsTable).delete().eq('id', adjustmentId),
  );

  Future<void> _pushSnapshotToSupabase(
    SupabaseClient client,
    WholesaleStockSnapshot s,
  ) async {
    if (s.shops.isNotEmpty) {
      await client
          .from(_shopsTable)
          .upsert(s.shops.map((e) => e.toJson()).toList());
    }
    if (s.branches.isNotEmpty) {
      await client
          .from(_branchesTable)
          .upsert(s.branches.map((e) => e.toJson()).toList());
    }
    if (s.invoices.isNotEmpty) {
      await client
          .from(_invoicesTable)
          .upsert(s.invoices.map((e) => e.toJson()).toList());
    }
    if (s.reports.isNotEmpty) {
      await client
          .from(_reportsTable)
          .upsert(s.reports.map((e) => e.toJson()).toList());
    }
    if (s.adjustments.isNotEmpty) {
      await client
          .from(_adjustmentsTable)
          .upsert(s.adjustments.map((e) => e.toJson()).toList());
    }
  }

  Future<void> _runSupabase(Future<dynamic> Function() action) async {
    if (_client == null) return;
    try {
      await action();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Supabase sync error: $e');
      }
    }
  }

  List<T> _mapRows<T>(
    List<dynamic> rows,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return rows
        .map((row) => fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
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
