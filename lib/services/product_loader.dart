import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class ProductLoader {
  static Future<Map<String, dynamic>> loadProducts() async {
    final String jsonStr =
    await rootBundle.loadString("assets/categories_with_handles.json");
    return json.decode(jsonStr) as Map<String, dynamic>;
  }
}
