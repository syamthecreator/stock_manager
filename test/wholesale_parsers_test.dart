import 'package:flutter_test/flutter_test.dart';
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';
import 'package:stock_manager/features/shops/services/document_export_service.dart';
import 'package:stock_manager/features/shops/services/stock_file_parser.dart';

void main() {
  group('InvoicePdfParser', () {
    test(
      'parses B2B-RJ-116-26-27 Tax Invoice without double-counting e-Way Bill',
      () {
        const sampleText = '''
Tax Invoice
RAIGON ART GALLERY
Consignee (Ship to)
Lulu Hypermarket , Trivandrum
A Div. of LISMP Ltd, TC 91/270-2
Anayara P.O, Kadakampally, TVM PIN: 695029
GSTIN/UIN : 32AABCL0212H1ZB
Invoice No. e-Way Bill No.
B2B-RJ-116-26-27 512103726317
Reference No. & Date.
PONumber: 4506671008 dt. 10-Nov-26
Dated
10-Nov-26
1 1912365-HW P/Frame RJ Thread Muslim 1 39211100 3.00 NOS 1,652.00 NOS 4,956.00
2 1912364-HW P/Frame Raigonart 20 X 30 8D 39211100 5.00 NOS 1,102.00 NOS 5,510.00
3 1912352-HW P/Frame Raigonart 20 X 30 39211100 6.00 NOS 1,541.00 NOS 9,246.00
4 1911809
-HW P/Frame Raigonart 19 X 19 39211100 8.00 NOS 729.32 NOS 5,834.56
5 1911807- HW P/Frame RJ 11 X 11 Normal 39211100 8.00 NOS 306.27 NOS 2,450.16
6 2152386-HW P/Frame Raigonart 12x12CR 39211100 8.00 NOS 355.30 NOS 2,842.40
7 2011877HW P/Frame Raigonart R/Crs 16x16 39211100 10.00 NOS 550.00 NOS 5,500.00
8 2011875-HW P/Frame Raigonart K/Mat 20*20 39211100 14.00 NOS 727.00 NOS 10,178.00
9 2011873-HW P/Frame Raigonart K/Mat 20*30 39211100 15.00 NOS 991.50 NOS 14,872.50
10 2074845 - HW P/Frame Raigonart 18x12 CR 39211100 15.00 NOS 440.00 NOS 6,600.00
11 1912354-HW P/Frame Raigonart 18 X 6 39211100 20.00 NOS 303.00 NOS 6,060.00
12 1911805 -HW P/Frame Raigonart 7*7 39211100 50.00 NOS 136.61 NOS 6,830.50
13 1911802 - HW P/Frame Raigonart 18*12-23 39211100 110.00 NOS 312.88 NOS 34,416.80
Total 272.00 NOS

e-Way Bill
39211100 1912365-HW P/Frame RJ Thread Muslim 1 3 NOS 4,956.00 9+9
''';

        final parsed = InvoicePdfParser.parseText(sampleText);
        expect(parsed.invoiceNumber, 'B2B-RJ-116-26-27');
        expect(parsed.invoiceDate, '10-Nov-26');
        expect(parsed.poNumber, '4506671008');
        expect(parsed.consigneeText.toLowerCase(), contains('trivandrum'));
        expect(parsed.items.length, 13);
        expect(parsed.totalQty, 272);
      },
    );

    test(
      'parses B2B-RJ-111-26-27 with lowercase nos and compact HWP description',
      () {
        const sampleText = '''
Tax Invoice
Buyer (Bill to)
LULU INTERNATIONAL SHOPPING MALLS PVT LTD
34/1000, LULU INTERNATIONAL SHOPPING MALL, NH-47, EDAPALLY, Ernakulam, Kerala, 682024
GSTIN/UIN : 32AABCL0212H1ZB
Invoice No. e-Way Bill No.
B2B-RJ-111-26-27 522100810278
Dated 3-Nov-26
1 1912352-HW P/Frame Raigonart 20 X 30 39211100 6.00 nos 1,541.00 nos 9,246.00
2 1912355-HW P/Frame RJ 12 X 24 39211100 8.00 nos 828.03 nos 6,624.24
3 2428215-HW P/Frame Raigonart 12*24 KCR 39211100 8.00 nos 760.00 nos 6,080.00
4 2865448 HWP/FrameRaigon18*12Leather 39211100 9.00 nos 949.55 nos 8,545.95
5 2011873-HW P/Frame Raigonart K/Mat 20*30 39211100 12.00 nos 991.50 nos 11,898.00
6 2861686-HW Photo frame Raigon 7*15 39211100 25.00 nos 219.78 nos 5,494.50
7 1911802 - HW P/Frame Raigonart 18*12-23 39211100 40.00 nos 312.88 nos 12,515.20
8 1911805 -HW P/Frame Raigonart 7*7 39211100 50.00 nos 136.61 nos 6,830.50
Total 158.00 nos
''';

        final parsed = InvoicePdfParser.parseText(sampleText);
        expect(parsed.invoiceNumber, 'B2B-RJ-111-26-27');
        expect(parsed.items.length, 8);
        expect(parsed.totalQty, 158);
      },
    );
  });

  group('SalesCsvParser', () {
    test('splits by site, handles quoted site names, sums -1 cancellations, and skips total row', () {
      const csv = '''
Site Name,Site,Date,Brand,Article,Barcode,Material description,Sal Qty Sal Unit,MRP,Sales at retail,Sales at retail with tax,MC Descriptiion,BillType
"Lulu Hypermarket, Kochi",9201,2026-07-01,HOMEWELL,1911802,2280035475914,HW P/Frame Raigonart 18*12-23,8,710,2888.14,3408,Photo Frames,FP
"Lulu Hypermarket, Kochi",9201,2026-07-05,HOMEWELL,1911802,2280035475914,HW P/Frame Raigonart 18*12-23,-1,710,-361.02,-426,Photo Frames,FP
"Lulu Hypermarket, Kochi",9201,2026-07-05,HOMEWELL,1911802,2280035475914,HW P/Frame Raigonart 18*12-23,16,710,5776.28,6816,Photo Frames,FP
LuLu Express Freshmarket,9216,2026-07-01,HOMEWELL,1911805,2280035476249,HW P/Frame Raigonart 7*7,5,310,1097.46,1295,Photo Frames,FP
,,,,,,,28,382721,503854.26,594548,,
''';

      final parsed = SalesCsvParser.parseCsv(csv);
      expect(parsed.siteGroups.length, 2);

      final kochi = parsed.siteGroups.firstWhere((g) => g.siteCode == '9201');
      expect(kochi.siteName, 'Lulu Hypermarket, Kochi');
      expect(kochi.totalSoldQty, 23);
      expect(kochi.dateRangeStart, '2026-07-01');
      expect(kochi.dateRangeEnd, '2026-07-05');

      final express = parsed.siteGroups.firstWhere((g) => g.siteCode == '9216');
      expect(express.siteName, 'LuLu Express Freshmarket');
      expect(express.totalSoldQty, 5);
    });
  });

  group('DocumentExportService', () {
    test('generates valid PDF bytes for an invoice', () async {
      final invoice = Invoice(
        id: 'inv_1',
        shopId: 'shop_1',
        branchId: 'branch_1',
        invoiceNumber: 'B2B-DEMO-020',
        invoiceDate: '14-Dec-26',
        totalQty: 5,
        items: const [
          LineItem(articleCode: '1911802', description: 'Frame A', quantity: 5),
        ],
        uploadedAt: DateTime(2026, 12, 14),
      );
      final bytes = await DocumentExportService.buildInvoicePdf(
        invoice,
        branchName: 'Kochi',
      );
      expect(bytes.length, greaterThan(100));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('generates valid XLSX bytes for a sales report', () {
      final report = SalesReport(
        id: 'rep_1',
        shopId: 'shop_1',
        branchId: 'branch_1',
        siteCode: '9301',
        fileName: 'Demo_Sales.xlsx',
        fileHash: 'abc',
        dateRangeStart: '14-Dec-26',
        dateRangeEnd: '14-Dec-26',
        totalSoldQty: 12,
        items: const [
          LineItem(articleCode: '1911805', description: 'Frame B', quantity: 12),
        ],
        uploadedAt: DateTime(2026, 12, 14),
      );
      final bytes = DocumentExportService.buildSalesReportXlsx(
        report,
        branchName: 'Kochi',
      );
      expect(bytes.length, greaterThan(100));
      expect(String.fromCharCodes(bytes.take(2)), 'PK');
    });
  });
}
