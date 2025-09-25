import 'package:flutter/material.dart';
import '../services/shopify_public_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  double? livePrice;
  String? selectedColor;

  @override
  void initState() {
    super.initState();
    if (widget.product['handle'] != null) {
      ShopifyPublicService.fetchProductPrice(widget.product['handle']).then((price) {
        if (mounted) setState(() => livePrice = price);
      });
    }
    if (widget.product['colors'] != null && widget.product['colors'].isNotEmpty) {
      selectedColor = widget.product['colors'][0]['name'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: Text(product['name']),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 🖼 Product image
          if (product['images'] != null && product['images'].isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              child: Image.asset(
                product['images'][0],
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
              ),
            ),

          // 📜 Scrollable info
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🛋 Name + price
                  Text(
                    product['name'],
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    livePrice != null
                        ? "₱${livePrice!.toStringAsFixed(2)}"
                        : (product['price'] != 0 ? "₱${product['price']}" : "Loading price..."),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const SizedBox(height: 16),

                  // 🎨 Color selector
                  if (product['colors'] != null && product['colors'].isNotEmpty) ...[
                    const Text("Available Colors", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final color in product['colors'])
                          ChoiceChip(
                            label: Text(color['name']),
                            selected: selectedColor == color['name'],
                            onSelected: (_) => setState(() => selectedColor = color['name']),
                            selectedColor: Colors.black,
                            labelStyle: TextStyle(
                              color: selectedColor == color['name'] ? Colors.white : Colors.black,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 📝 Description
                  if (product['description'] != null) ...[
                    const Text("Description", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(product['description']),
                    const SizedBox(height: 16),
                  ],

                  // 📐 Specs
                  if (product['specs'] != null) ...[
                    const Text("Specifications", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    if (product['specs']['dimensions'] != null)
                      Text("📏 ${product['specs']['dimensions']['width']} x ${product['specs']['dimensions']['depth']} x ${product['specs']['dimensions']['height']} cm"),
                    if (product['specs']['weight'] != null) Text("⚖️ ${product['specs']['weight']}"),
                    if (product['specs']['materials'] != null) Text("🪵 ${product['specs']['materials']}"),
                    const SizedBox(height: 16),
                  ],

                  // ⭐ Features
                  if (product['features'] != null) ...[
                    const Text("Features", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    for (final feature in product['features']) Text("• $feature"),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),

          // 🔘 AR Button fixed at bottom
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.view_in_ar, color: Colors.white),
                  label: const Text("View in AR", style: TextStyle(fontSize: 16, color: Colors.white)),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/ar-view',
                      arguments: product['modelPath'],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
