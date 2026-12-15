import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:stock_manager/features/shops/models/stock_manager_models.dart';

class DocumentExportService {
  DocumentExportService._();

  static Future<Uint8List> buildInvoicePdf(
    Invoice invoice, {
    required String branchName,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'INVOICE',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    invoice.invoiceNumber,
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey800,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    branchName,
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  if (invoice.invoiceDate != null &&
                      invoice.invoiceDate!.isNotEmpty)
                    pw.Text(
                      'Date: ${invoice.invoiceDate}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  if (invoice.poNumber != null && invoice.poNumber!.isNotEmpty)
                    pw.Text(
                      'PO: ${invoice.poNumber}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                ],
              ),
            ],
          ),
          if (invoice.consigneeName != null &&
              invoice.consigneeName!.isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Text(
              'Consignee: ${invoice.consigneeName}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ],
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey800,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9.5),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            columnWidths: {
              0: const pw.FixedColumnWidth(32),
              1: const pw.FixedColumnWidth(90),
              2: const pw.FlexColumnWidth(),
              3: const pw.FixedColumnWidth(56),
            },
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.centerRight,
            },
            headers: ['#', 'Article', 'Description', 'Qty'],
            data: [
              for (var i = 0; i < invoice.items.length; i++)
                [
                  '${i + 1}',
                  invoice.items[i].articleCode,
                  invoice.items[i].description,
                  '${invoice.items[i].quantity}',
                ],
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Total: ${invoice.totalQty} pcs (${invoice.items.length} items)',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Uint8List buildSalesReportXlsx(
    SalesReport report, {
    required String branchName,
  }) {
    final excel = Excel.createExcel();
    const sheetName = 'Sales Report';
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];

    sheet.appendRow([
      TextCellValue('Site Name'),
      TextCellValue('Site'),
      TextCellValue('Date'),
      TextCellValue('Article'),
      TextCellValue('Material description'),
      TextCellValue('Sal Qty Sal Unit'),
    ]);

    final siteCode = report.siteCode ?? '';
    final dateText = [
      if (report.dateRangeStart != null && report.dateRangeStart!.isNotEmpty)
        report.dateRangeStart!,
      if (report.dateRangeEnd != null &&
          report.dateRangeEnd!.isNotEmpty &&
          report.dateRangeEnd != report.dateRangeStart)
        report.dateRangeEnd!,
    ].join(' to ');

    for (final item in report.items) {
      sheet.appendRow([
        TextCellValue(branchName),
        TextCellValue(siteCode),
        TextCellValue(dateText),
        TextCellValue(item.articleCode),
        TextCellValue(item.description),
        IntCellValue(item.quantity),
      ]);
    }

    final encoded = excel.encode();
    return Uint8List.fromList(encoded ?? const []);
  }
}
