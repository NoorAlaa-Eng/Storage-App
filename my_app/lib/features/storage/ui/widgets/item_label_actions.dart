import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/item_label_service.dart';
import '../../models/storage_item.dart';

class ItemLabelActions extends StatefulWidget {
  const ItemLabelActions({super.key, required this.item});

  final StorageItem item;

  @override
  State<ItemLabelActions> createState() => _ItemLabelActionsState();
}

class _ItemLabelActionsState extends State<ItemLabelActions> {
  final _service = ItemLabelService();
  bool _isWorking = false;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          key: const Key('share-item-label'),
          onPressed: _isWorking ? null : () => _run(_service.share),
          icon: const Icon(Icons.share_outlined),
          label: const Text('Share label PDF'),
        ),
        OutlinedButton.icon(
          key: const Key('print-item-label'),
          onPressed: _isWorking ? null : () => _run(_service.print),
          icon: const Icon(Icons.print_outlined),
          label: const Text('Print label'),
        ),
      ],
    );
  }

  Future<void> _run(Future<void> Function(StorageItem) operation) async {
    setState(() => _isWorking = true);
    try {
      await operation(widget.item);
    } on PlatformException catch (error) {
      _showError('Could not complete the label action: ${error.message}');
    } on Exception catch (error) {
      _showError('Could not complete the label action: $error');
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
