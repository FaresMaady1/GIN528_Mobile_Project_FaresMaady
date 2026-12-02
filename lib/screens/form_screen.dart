import 'package:flutter/material.dart';

import '../logic/rules.dart';
import '../models/item.dart';
import '../services/barcode_api.dart';

/// The Add / Edit form. If [item] is null we are adding, otherwise editing.
/// When the form is valid, the saved item is returned with Navigator.pop.
class FormScreen extends StatefulWidget {
  final Item? item;

  const FormScreen({super.key, this.item});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _barcodeController;
  DateTime? _expiry;
  String? _storage;

  bool _loading = false; // true while waiting for the barcode web service
  String? _lookupError; // "Product not found" / "No connection, try again"

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    // When editing, start with the item's current values.
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _barcodeController = TextEditingController(text: widget.item?.barcode ?? '');
    _expiry = widget.item?.expiry;
    _storage = widget.item?.storage;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  /// Calls the web service and fills the name if the product is found.
  Future<void> _lookUp() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) {
      setState(() => _lookupError = 'Enter a barcode first');
      return;
    }

    setState(() {
      _loading = true; // shows the progress indicator, disables the button
      _lookupError = null;
    });

    final result = await BarcodeApi.lookUp(barcode);
    if (!mounted) return; // the user left the screen while waiting

    setState(() {
      _loading = false;
      switch (result.status) {
        case LookupStatus.found:
          _nameController.text = result.name;
        case LookupStatus.notFound:
          _lookupError = 'Product not found';
        case LookupStatus.noConnection:
          _lookupError = 'No connection, try again';
      }
    });
  }

  void _save() {
    // validate() runs every validator and shows the error messages.
    // Nothing is saved while one of them fails.
    if (!_formKey.currentState!.validate()) return;

    final item = Item(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiry: _expiry!,
      storage: _storage!,
      barcode: _barcodeController.text.trim(),
    );
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit item' : 'Add item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Barcode (optional) + Look up button.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcodeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Barcode (optional)',
                      border: const OutlineInputBorder(),
                      errorText: _lookupError,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: FilledButton.tonal(
                    // null = disabled while loading
                    onPressed: _loading ? null : _lookUp,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Look up'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Name: required, at most 40 characters.
            TextFormField(
              controller: _nameController,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) return 'Name is required';
                if (name.length > 40) return 'Name must be at most 40 characters';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Expiry date: chosen with a date picker, not in the past when adding.
            FormField<DateTime>(
              initialValue: _expiry,
              validator: (value) {
                if (value == null) return 'Choose an expiry date';
                if (!_isEditing && daysLeft(value, today) < 0) {
                  return 'The expiry date cannot be in the past';
                }
                return null;
              },
              builder: (field) => InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Expiry date',
                  border: const OutlineInputBorder(),
                  errorText: field.errorText,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(field.value == null
                          ? 'No date chosen'
                          : formatDate(field.value!)),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Pick date'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: field.value ?? today,
                          // When adding, past days cannot be picked at all.
                          firstDate: _isEditing ? DateTime(2000) : today,
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          _expiry = picked;
                          field.didChange(picked);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Storage location (rule C): chosen from a list.
            DropdownButtonFormField<String>(
              initialValue: _storage,
              decoration: const InputDecoration(
                labelText: 'Storage location',
                border: OutlineInputBorder(),
              ),
              items: storageLocations
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (value) => setState(() => _storage = value),
              validator: (value) =>
                  value == null ? 'Choose a storage location' : null,
            ),
            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
