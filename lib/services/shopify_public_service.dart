import 'dart:convert';
import 'package:http/http.dart' as http;

class ShopifyPublicService {
  /// Fetch live product price from Shopify public endpoints.
  static Future<double?> fetchProductPrice(String handle) async {
    final candidates = [
      Uri.parse("https://mandauefoam.ph/products/$handle.js"),
      Uri.parse("https://mandauefoam.ph/products/$handle.json"),
    ];

    for (final uri in candidates) {
      try {
        final response = await http.get(uri);
        if (response.statusCode != 200) continue;

        final data = json.decode(response.body);

        // Case 1: .json endpoint wraps in {"product": {...}}
        if (data is Map && data.containsKey("product")) {
          final variants = data["product"]["variants"] as List<dynamic>?;
          if (variants != null && variants.isNotEmpty) {
            final price = variants[0]["price"].toString();
            return double.tryParse(price);
          }
        }

        // Case 2: .js endpoint returns raw product object
        if (data is Map && data.containsKey("variants")) {
          final variants = data["variants"] as List<dynamic>?;
          if (variants != null && variants.isNotEmpty) {
            final price = variants[0]["price"].toString();
            return double.tryParse(price);
          }
        }

      } catch (e) {
        print("Shopify fetch error for $handle: $e");
      }
    }

    return null; // fallback if nothing worked
  }
}
