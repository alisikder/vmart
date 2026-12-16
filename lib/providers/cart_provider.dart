import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../utils/app_constants.dart';

/// Manages local shopping cart state for both guests and logged-in customers.
class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  int get totalItemCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.lineTotal);

  double get deliveryFee => AppConstants.calculateDeliveryFee(subtotal);

  double get grandTotal => subtotal + deliveryFee;

  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.prefCartJson);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _items
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(CartItem.fromJson),
          );
        notifyListeners();
      }
    } catch (_) {
      // Ignore malformed persisted demo cart data.
    }
  }

  void addToCart(
    Product product, {
    ProductVariant? variant,
    int quantity = 1,
  }) {
    final effectiveVariant =
        variant ?? (product.variants.isNotEmpty ? product.variants.first : null);
    final availableStock = product.stockForVariant(effectiveVariant);
    if (availableStock <= 0 || quantity <= 0) return;

    final targetKey = '${product.id}_${effectiveVariant?.id ?? 'default'}';
    final existingIndex = _items.indexWhere((i) => i.lineKey == targetKey);

    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      final nextQty = (existing.quantity + quantity).clamp(1, availableStock);
      _items[existingIndex] = existing.copyWith(quantity: nextQty);
    } else {
      final clampedQty = quantity.clamp(1, availableStock);
      _items.add(
        CartItem(
          product: product,
          selectedVariant: effectiveVariant,
          quantity: clampedQty,
        ),
      );
    }

    notifyListeners();
    _persistCart();
  }

  void updateQuantity(String lineKey, int newQuantity) {
    final index = _items.indexWhere((i) => i.lineKey == lineKey);
    if (index < 0) return;

    if (newQuantity <= 0) {
      _items.removeAt(index);
    } else {
      final item = _items[index];
      final maxStock = item.maxAvailableStock;
      final clamped = maxStock > 0 ? newQuantity.clamp(1, maxStock) : 1;
      _items[index] = item.copyWith(quantity: clamped);
    }

    notifyListeners();
    _persistCart();
  }

  void removeItem(String lineKey) {
    _items.removeWhere((i) => i.lineKey == lineKey);
    notifyListeners();
    _persistCart();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _persistCart();
  }

  Future<void> _persistCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_items.map((i) => i.toJson()).toList());
      await prefs.setString(AppConstants.prefCartJson, encoded);
    } catch (_) {
      // Non-critical demo persistence.
    }
  }
}
