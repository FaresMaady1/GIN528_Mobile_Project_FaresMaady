import 'dart:convert';

import 'package:http/http.dart' as http;

/// The 3 possible results of a barcode lookup.
enum LookupStatus { found, notFound, noConnection }

class LookupResult {
  final LookupStatus status;
  final String name; // only filled when status is found

  const LookupResult(this.status, [this.name = '']);
}

/// Looks up a barcode on Open Food Facts and returns the product name.
class BarcodeApi {
  static Future<LookupResult> lookUp(String barcode) async {
    final url = Uri.parse(
      'https://world.openfoodfacts.org/api/v2/product/$barcode.json?fields=product_name',
    );
    try {
      final response = await http
          .get(url, headers: {'User-Agent': 'PocketPantry/1.0 (student project)'})
          .timeout(const Duration(seconds: 10));

      // The API answers with JSON even when the product is not found
      // (status 0), so we read the body whatever the HTTP code is.
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final product = data['product'] as Map<String, dynamic>?;
      final name = (product?['product_name'] ?? '').toString().trim();

      if (data['status'] == 1 && name.isNotEmpty) {
        return LookupResult(LookupStatus.found, name);
      }
      return const LookupResult(LookupStatus.notFound);
    } catch (_) {
      // No internet, timeout, or a response that is not JSON.
      return const LookupResult(LookupStatus.noConnection);
    }
  }
}
