import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/item.dart';

/// Saves and loads the item list on the phone with shared_preferences.
/// The whole list is stored as one JSON string under the key 'items'.
class Storage {
  static const _key = 'items';

  /// Reads the saved list. Returns an empty list the first time.
  static Future<List<Item>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return [];
    final list = jsonDecode(text) as List<dynamic>;
    return list.map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Saves the whole list (called after every add, edit or delete).
  static Future<void> saveItems(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(items.map((i) => i.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
