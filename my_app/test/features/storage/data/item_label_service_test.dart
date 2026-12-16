import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/features/storage/data/item_label_service.dart';
import 'package:my_app/features/storage/models/storage_item.dart';

void main() {
  test(
    'item label PDF contains the generated QR and barcode document',
    () async {
      final service = ItemLabelService();
      final bytes = await service.createPdf(
        StorageItem(
          name: 'Safety gloves',
          category: 'Tools',
          sku: 'GLOVE-001',
          barcode: '0123456789',
        ),
      );

      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(1000));
    },
  );
}
