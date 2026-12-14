import 'package:stock_manager/features/shops/models/stock_manager_models.dart';

class ParsedInvoicePdf {
  const ParsedInvoicePdf({
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.poNumber,
    required this.consigneeText,
    required this.items,
  });

  final String invoiceNumber;
  final String? invoiceDate;
  final String? poNumber;
  final String consigneeText;
  final List<WholesaleLineItem> items;

  int get totalQty => items.fold(0, (sum, item) => sum + item.quantity);
}

class ParsedSiteSalesGroup {
  const ParsedSiteSalesGroup({
    required this.siteCode,
    required this.siteName,
    required this.dateRangeStart,
    required this.dateRangeEnd,
    required this.items,
  });

  final String siteCode;
  final String? siteName;
  final String? dateRangeStart;
  final String? dateRangeEnd;
  final List<WholesaleLineItem> items;

  int get totalSoldQty => items.fold(0, (sum, item) => sum + item.quantity);
}

class ParsedSalesCsv {
  const ParsedSalesCsv({required this.fileHash, required this.siteGroups});

  final String fileHash;
  final List<ParsedSiteSalesGroup> siteGroups;
}

class InvoicePdfParser {
  InvoicePdfParser._();

  static final RegExp _invoiceNoRegex = RegExp(
    r'\b(B2B-[A-Z0-9-]+)\b',
    caseSensitive: false,
  );
  static final RegExp _dateRegex = RegExp(r'\b(\d{1,2}-[A-Za-z]{3}-\d{2,4})\b');
  static final RegExp _poRegex = RegExp(
    r'PONumber\s*:\s*([A-Za-z0-9-]+)',
    caseSensitive: false,
  );

  static final RegExp _itemLineRegex = RegExp(
    r'(?:^\d+\s+)?(\d{6,9})[\s\-]*([A-Za-z].*?)\s+\d{6,8}\s+(\d+(?:\.\d+)?)\s*(?:NOS|PCS|UNT|SET)\b',
    caseSensitive: false,
  );

  static ParsedInvoicePdf parseText(String rawText) {
    final eWayIdx = rawText.indexOf(
      RegExp(r'\be-Way Bill\b', caseSensitive: false),
    );
    final taxInvoiceOnly = _stripEwayBillPages(rawText, fallbackIdx: eWayIdx);

    final invoiceNumber =
        _invoiceNoRegex.firstMatch(taxInvoiceOnly)?.group(1)?.trim() ?? '';
    final invoiceDate = _dateRegex.firstMatch(taxInvoiceOnly)?.group(1)?.trim();
    final poNumber = _poRegex.firstMatch(taxInvoiceOnly)?.group(1)?.trim();

    final consigneeText = _extractConsignee(taxInvoiceOnly);
    final items = _extractLineItems(taxInvoiceOnly);

    return ParsedInvoicePdf(
      invoiceNumber: invoiceNumber,
      invoiceDate: invoiceDate,
      poNumber: poNumber,
      consigneeText: consigneeText,
      items: items,
    );
  }

  static String _stripEwayBillPages(
    String rawText, {
    required int fallbackIdx,
  }) {
    final ewayPageMatch = RegExp(
      r'(?:^|\n)\s*(?:Page\s+\d+\s*\n\s*)?e-Way Bill\s*(?:\n|$)',
      caseSensitive: false,
    ).firstMatch(rawText);

    if (ewayPageMatch != null && ewayPageMatch.start > 100) {
      return rawText.substring(0, ewayPageMatch.start);
    }
    if (fallbackIdx > 500 &&
        !rawText
            .substring(fallbackIdx, (fallbackIdx + 20).clamp(0, rawText.length))
            .toLowerCase()
            .contains('no.')) {
      return rawText.substring(0, fallbackIdx);
    }
    return rawText;
  }

  static String _extractConsignee(String text) {
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    for (var i = 0; i < lines.length; i++) {
      final lower = lines[i].toLowerCase();
      if (lower.contains('consignee') || lower.contains('buyer (bill to)')) {
        final collected = <String>[];
        for (var j = i + 1; j < lines.length && j <= i + 5; j++) {
          final nextLower = lines[j].toLowerCase();
          if (nextLower.startsWith('gstin') ||
              nextLower.startsWith('state name') ||
              nextLower.startsWith('buyer (bill to)') ||
              nextLower.startsWith('invoice no')) {
            break;
          }
          collected.add(lines[j]);
        }
        if (collected.isNotEmpty) {
          return collected.join(', ');
        }
      }
    }
    return '';
  }

  static List<WholesaleLineItem> _extractLineItems(String text) {
    final rawLines = text
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final mergedLines = <String>[];
    for (final line in rawLines) {
      final isContinuation =
          mergedLines.isNotEmpty &&
          (line.startsWith('-HW') ||
              line.startsWith('HW') ||
              line.startsWith('& Sales')) &&
          !RegExp(r'^\d+\s+\d{6,9}').hasMatch(line);

      if (isContinuation) {
        mergedLines[mergedLines.length - 1] = '${mergedLines.last} $line'
            .replaceAll(RegExp(r'\s+'), ' ');
      } else {
        mergedLines.add(line);
      }
    }

    final Map<String, WholesaleLineItem> byArticle = {};
    for (final line in mergedLines) {
      final match = _itemLineRegex.firstMatch(line);
      if (match == null) continue;

      final articleCode = match.group(1)!.trim();
      var description = match.group(2)!.trim();
      if (description.startsWith('-')) {
        description = description.substring(1).trim();
      }
      final qtyDouble = double.tryParse(match.group(3)!) ?? 0;
      final qty = qtyDouble.round();
      if (qty <= 0) continue;

      final existing = byArticle[articleCode];
      if (existing != null) {
        byArticle[articleCode] = WholesaleLineItem(
          articleCode: articleCode,
          description: existing.description,
          quantity: existing.quantity + qty,
        );
      } else {
        byArticle[articleCode] = WholesaleLineItem(
          articleCode: articleCode,
          description: description,
          quantity: qty,
        );
      }
    }

    return byArticle.values.toList();
  }
}

class SalesCsvParser {
  SalesCsvParser._();

  static ParsedSalesCsv parseCsv(
    String csvContent, {
    String? fallbackSiteCode,
  }) {
    final normalized = csvContent
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final fileHash = _fnv1aHex(normalized.trim());

    final lines = normalized
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      return ParsedSalesCsv(fileHash: fileHash, siteGroups: const []);
    }

    final headers = _parseCsvRow(lines.first)
        .map((h) => h.trim().toLowerCase())
        .toList();

    final articleIdx = _findCol(headers, [
      'article',
      'article code',
      'item code',
      'sku',
    ]);
    final descIdx = _findCol(headers, [
      'material description',
      'description',
      'item name',
      'material',
    ]);
    final qtyIdx = _findCol(headers, [
      'sal qty sal unit',
      'sal qty',
      'qty',
      'quantity',
      'sold qty',
    ]);
    final siteIdx = _findCol(headers, ['site', 'site code', 'branch code']);
    final siteNameIdx = _findCol(headers, [
      'site name',
      'branch name',
      'store name',
    ]);
    final dateIdx = _findCol(headers, ['date', 'bill date', 'sale date']);

    if (articleIdx == -1 || qtyIdx == -1) {
      throw const FormatException(
        'Report is missing required columns (Article and Sal Qty).',
      );
    }

    final Map<String, _SiteAccumulator> siteMap = {};

    for (var i = 1; i < lines.length; i++) {
      final row = _parseCsvRow(lines[i]);
      if (row.length <= articleIdx || row.length <= qtyIdx) continue;

      final articleCode = row[articleIdx].trim();
      if (articleCode.isEmpty) continue;

      final qty = (double.tryParse(row[qtyIdx].trim()) ?? 0).round();
      final description = (descIdx != -1 && row.length > descIdx)
          ? row[descIdx].trim()
          : articleCode;

      final siteCode =
          (siteIdx != -1 &&
              row.length > siteIdx &&
              row[siteIdx].trim().isNotEmpty)
          ? row[siteIdx].trim()
          : (fallbackSiteCode ?? 'default');

      final siteName =
          (siteNameIdx != -1 &&
              row.length > siteNameIdx &&
              row[siteNameIdx].trim().isNotEmpty)
          ? row[siteNameIdx].trim()
          : null;

      final dateVal =
          (dateIdx != -1 &&
              row.length > dateIdx &&
              row[dateIdx].trim().isNotEmpty)
          ? row[dateIdx].trim()
          : null;

      final acc = siteMap.putIfAbsent(
        siteCode,
        () => _SiteAccumulator(siteCode),
      );
      if (siteName != null && acc.siteName == null) {
        acc.siteName = siteName;
      }
      if (dateVal != null) {
        acc.dates.add(dateVal);
      }
      acc.addItem(articleCode, description, qty);
    }

    final groups = siteMap.values.map((acc) {
      acc.dates.sort();
      return ParsedSiteSalesGroup(
        siteCode: acc.siteCode,
        siteName: acc.siteName,
        dateRangeStart: acc.dates.isEmpty ? null : acc.dates.first,
        dateRangeEnd: acc.dates.isEmpty ? null : acc.dates.last,
        items: acc.items.values.toList(),
      );
    }).toList();

    return ParsedSalesCsv(fileHash: fileHash, siteGroups: groups);
  }

  static int _findCol(List<String> headers, List<String> candidates) {
    for (final candidate in candidates) {
      final idx = headers.indexOf(candidate);
      if (idx != -1) return idx;
    }
    return -1;
  }

  static List<String> _parseCsvRow(String line) {
    final result = <String>[];
    final buffer = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(ch);
      }
    }
    result.add(buffer.toString());
    return result;
  }

  static String _fnv1aHex(String input) {
    var hash = 0x811c9dc5;
    for (final codeUnit in input.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}

class _SiteAccumulator {
  _SiteAccumulator(this.siteCode);

  final String siteCode;
  String? siteName;
  final List<String> dates = [];
  final Map<String, WholesaleLineItem> items = {};

  void addItem(String articleCode, String description, int qty) {
    final existing = items[articleCode];
    if (existing != null) {
      items[articleCode] = WholesaleLineItem(
        articleCode: articleCode,
        description: existing.description.isNotEmpty
            ? existing.description
            : description,
        quantity: existing.quantity + qty,
      );
    } else {
      items[articleCode] = WholesaleLineItem(
        articleCode: articleCode,
        description: description,
        quantity: qty,
      );
    }
  }
}
