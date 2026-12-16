import 'dart:typed_data';

import 'package:excel_community/excel_community.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'warehouse_report_service.dart';

class ReportExportService {
  Uint8List createExcel(WarehouseReportData report) {
    final workbook = Excel.createExcel();
    final sheet = workbook['Sheet1'];
    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('386B58'),
      fontColorHex: ExcelColor.white,
    );
    for (var column = 0; column < report.headers.length; column++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: column, rowIndex: 0),
      );
      cell.value = TextCellValue(report.headers[column]);
      cell.cellStyle = headerStyle;
    }

    for (var rowIndex = 0; rowIndex < report.rows.length; rowIndex++) {
      final row = report.rows[rowIndex];
      for (var columnIndex = 0; columnIndex < row.length; columnIndex++) {
        sheet
            .cell(
              CellIndex.indexByColumnRow(
                columnIndex: columnIndex,
                rowIndex: rowIndex + 1,
              ),
            )
            .value = _excelValue(
          row[columnIndex],
        );
      }
    }

    final bytes = workbook.encode();
    if (bytes == null || bytes.isEmpty) {
      throw StateError('The Excel report could not be generated.');
    }
    return Uint8List.fromList(bytes);
  }

  Future<Uint8List> createPdf(WarehouseReportData report) async {
    final document = pw.Document();
    final tableRows = [
      report.headers,
      for (final row in report.rows)
        [for (final value in row) _displayValue(value)],
    ];
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              report.title,
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text('Generated: ${_displayValue(report.generatedAt)}'),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            context: context,
            data: tableRows,
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 8,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF386B58),
            ),
            cellStyle: const pw.TextStyle(fontSize: 7),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 4,
            ),
          ),
        ],
      ),
    );
    return document.save();
  }

  CellValue _excelValue(Object? value) => switch (value) {
    int number => IntCellValue(number),
    double number => DoubleCellValue(number),
    _ => TextCellValue(_displayValue(value)),
  };

  String _displayValue(Object? value) {
    if (value is DateTime) {
      final local = value.toLocal();
      return '${local.year.toString().padLeft(4, '0')}-'
          '${local.month.toString().padLeft(2, '0')}-'
          '${local.day.toString().padLeft(2, '0')} '
          '${local.hour.toString().padLeft(2, '0')}:'
          '${local.minute.toString().padLeft(2, '0')}';
    }
    return value?.toString() ?? '';
  }
}
