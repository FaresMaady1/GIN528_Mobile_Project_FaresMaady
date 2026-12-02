import 'package:flutter/material.dart';

import '../logic/rules.dart';
import '../models/item.dart';
import '../widgets/status_label.dart';
import 'form_screen.dart';

/// Shows all the fields of one item, with an Edit and a Delete button.
/// The list screen gives two functions: onSave (after edit) and onDelete.
class DetailScreen extends StatefulWidget {
  final Item item;
  final Future<void> Function(Item item) onSave;
  final Future<void> Function(Item item) onDelete;

  const DetailScreen({
    super.key,
    required this.item,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Item _item; // kept in state so the screen shows the edited values

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(item: _item)),
    );
    if (updated == null) return; // user pressed back
    await widget.onSave(updated);
    setState(() => _item = updated);
  }

  Future<void> _delete() async {
    // The dialog returns true for Delete, false (or null) for Cancel.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${_item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return; // only Delete removes the item

    await widget.onDelete(_item);
    if (mounted) Navigator.pop(context); // back to the list
  }

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(_item.expiry, DateTime.now());

    return Scaffold(
      appBar: AppBar(title: Text(_item.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _row('Name', Text(_item.name)),
          _row('Status', Align(
            alignment: Alignment.centerLeft,
            child: StatusLabel(status: statusFor(days)),
          )),
          _row('Expiry date', Text(formatDate(_item.expiry))),
          _row('Days left', Text(daysText(days))),
          _row('Storage location', Text(_item.storage)),
          _row('Barcode', Text(_item.barcode.isEmpty ? '—' : _item.barcode)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// One "label: value" line.
  Widget _row(String label, Widget value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: value),
        ],
      ),
    );
  }
}
