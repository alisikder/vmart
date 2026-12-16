import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_service.dart';

/// Holds product catalogue state for Home, Explore, and Product Detail screens.
class ProductProvider extends ChangeNotifier {
  final ProductService _productService;

  ProductProvider({ProductService? productService})
      : _productService = productService ?? ProductService();

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Product> get featuredProducts =>
      _products.where((p) => p.isFeatured).toList();

  List<String> get availableOrigins {
    final origins = _products
        .map((p) => p.originCountry)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['All', ...origins];
  }

  Product? findById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Future<void> loadProducts({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_products.isNotEmpty && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _productService.getProducts();
    } catch (e) {
      _errorMessage = 'Failed to load products: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
