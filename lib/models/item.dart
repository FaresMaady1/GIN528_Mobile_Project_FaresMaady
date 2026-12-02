/// The 3 allowed storage locations (my extra field, rule C).
const List<String> storageLocations = ['Fridge', 'Freezer', 'Pantry'];

/// One food item in the pantry.
class Item {
  final String id; // unique id, used to find the item when editing/deleting
  final String name;
  final DateTime expiry;
  final String storage; // one of storageLocations
  final String barcode; // optional, '' when empty

  Item({
    required this.id,
    required this.name,
    required this.expiry,
    required this.storage,
    this.barcode = '',
  });

  /// Converts the item to a Map so it can be saved as JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiry': expiry.toIso8601String(),
        'storage': storage,
        'barcode': barcode,
      };

  /// Builds an item back from a saved JSON Map.
  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json['id'] as String,
        name: json['name'] as String,
        expiry: DateTime.parse(json['expiry'] as String),
        storage: json['storage'] as String,
        barcode: (json['barcode'] ?? '') as String,
      );
}
