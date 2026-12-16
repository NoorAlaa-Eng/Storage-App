import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';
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
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          key: const Key('share-item-label'),
          onPressed: _isWorking ? null : () => _run(_service.share),
          icon: const Icon(Icons.share_outlined),
          label: Text(l10n.shareLabelPdf),
        ),
        OutlinedButton.icon(
          key: const Key('print-item-label'),
          onPressed: _isWorking ? null : () => _run(_service.print),
          icon: const Icon(Icons.print_outlined),
          label: Text(l10n.printLabel),
        ),
      ],
    );
  }

  Future<void> _run(Future<void> Function(StorageItem) operation) async {
    final l10n = context.l10n;
    setState(() => _isWorking = true);
    try {
      await operation(widget.item);
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(l10n.labelActionFailed(error.message ?? error.code));
      }
    } on Exception catch (error) {
      if (mounted) _showError(l10n.labelActionFailed('$error'));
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
