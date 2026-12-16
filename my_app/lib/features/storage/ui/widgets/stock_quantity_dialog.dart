import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';

Future<int?> showStockQuantityDialog(
  BuildContext context, {
  required String locationPath,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _StockQuantityDialog(locationPath: locationPath),
  );
}

class _StockQuantityDialog extends StatefulWidget {
  const _StockQuantityDialog({required this.locationPath});

  final String locationPath;

  @override
  State<_StockQuantityDialog> createState() => _StockQuantityDialogState();
}

class _StockQuantityDialogState extends State<_StockQuantityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addStock),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.locationPath),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('stock-location-quantity'),
              controller: _quantityController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.quantityToAdd),
              validator: (value) {
                final quantity = int.tryParse(value?.trim() ?? '');
                return quantity == null || quantity <= 0
                    ? l10n.quantityGreaterThanZero
                    : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, int.parse(_quantityController.text.trim()));
          },
          child: Text(l10n.addStock),
        ),
      ],
    );
  }
}
