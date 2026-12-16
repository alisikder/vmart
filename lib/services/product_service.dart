import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/product.dart';

/// Reads product catalogue data from bundled JSON assets.
/// Replace the internals with Dio HTTP calls when the backend API is ready.
class ProductService {
  static const String _productsAssetPath = 'assets/data/products.json';
  List<Product>? _cachedProducts;

  Future<List<Product>> getProducts() async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (_cachedProducts != null) {
      return List<Product>.unmodifiable(_cachedProducts!);
    }

    final rawJson = await rootBundle.loadString(_productsAssetPath);
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON list in products.json');
    }

    _cachedProducts = decoded
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();

    return List<Product>.unmodifiable(_cachedProducts!);
  }

  Future<Product?> getProductById(String id) async {
    final products = await getProducts();
    for (final product in products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }
}
