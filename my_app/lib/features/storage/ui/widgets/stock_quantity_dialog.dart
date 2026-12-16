import 'package:flutter/material.dart';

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
    return AlertDialog(
      title: const Text('Add stock'),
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
              decoration: const InputDecoration(labelText: 'Quantity to add'),
              validator: (value) {
                final quantity = int.tryParse(value?.trim() ?? '');
                return quantity == null || quantity <= 0
                    ? 'Enter a whole number greater than zero'
                    : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, int.parse(_quantityController.text.trim()));
          },
          child: const Text('Add stock'),
        ),
      ],
    );
  }
}
