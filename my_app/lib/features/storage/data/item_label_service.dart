import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/storage_item.dart';

class ItemLabelService {
  Future<Uint8List> createPdf(StorageItem item) async {
    final code = item.barcode ?? item.sku;
    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a6,
        margin: const pw.EdgeInsets.all(18),
        build: (context) => pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                item.name,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text('SKU: ${item.sku}', textAlign: pw.TextAlign.center),
              pw.SizedBox(height: 12),
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: code,
                width: 110,
                height: 110,
                drawText: false,
              ),
              pw.SizedBox(height: 12),
              pw.BarcodeWidget(
                barcode: pw.Barcode.code128(),
                data: code,
                width: 220,
                height: 56,
              ),
            ],
          ),
        ),
      ),
    );
    return document.save();
  }

  Future<void> share(StorageItem item) async {
    final bytes = await createPdf(item);
    await Printing.sharePdf(
      bytes: bytes,
      filename: '${_safeFilename(item.sku)}-label.pdf',
    );
  }

  Future<void> print(StorageItem item) async {
    final bytes = await createPdf(item);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }
}

String _safeFilename(String value) =>
    value.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
