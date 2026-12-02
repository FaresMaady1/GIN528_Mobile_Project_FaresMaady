import 'package:flutter/material.dart';

import '../logic/rules.dart';
import '../models/item.dart';
import '../services/storage.dart';
import '../widgets/status_label.dart';
import 'detail_screen.dart';
import 'form_screen.dart';

/// The main screen: the sorted list of items.
class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  List<Item> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  /// Reads the saved items when the app starts.
  Future<void> _loadItems() async {
    final items = await Storage.loadItems();
    setState(() => _items = items);
  }

  /// Updates the screen and saves the new list on the phone.
  Future<void> _setItems(List<Item> items) async {
    setState(() => _items = items);
    await Storage.saveItems(items);
  }

  /// Opens the form; if the user saves, the new item comes back here.
  Future<void> _addItem() async {
    final newItem = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => const FormScreen()),
    );
    if (newItem == null) return; // user pressed back
    await _setItems([..._items, newItem]);
  }

  /// Replaces the item that has the same id (after Edit).
  Future<void> _updateItem(Item updated) async {
    await _setItems([
      for (final item in _items) item.id == updated.id ? updated : item,
    ]);
  }

  /// Removes the item (after Delete is confirmed).
  Future<void> _deleteItem(Item deleted) async {
    await _setItems(_items.where((item) => item.id != deleted.id).toList());
  }

  void _openDetail(Item item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          item: item,
          onSave: _updateItem,
          onDelete: _deleteItem,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final sorted = sortItems(_items, today);

    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${_items.length})')),
      body: sorted.isEmpty
          ? const Center(child: Text('Your pantry is empty'))
          : ListView.separated(
              itemCount: sorted.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = sorted[index];
                final days = daysLeft(item.expiry, today);
                return ListTile(
                  title: Text(item.name),
                  subtitle: Text('${daysText(days)} · ${item.storage}'),
                  trailing: StatusLabel(status: statusFor(days)),
                  onTap: () => _openDetail(item),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        tooltip: 'Add item',
        child: const Icon(Icons.add),
      ),
    );
  }
}
