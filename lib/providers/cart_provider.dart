import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../utils/app_constants.dart';

/// Manages local shopping cart state for both guests and logged-in customers.
/// Each logged-in user has their own persisted cart key so items disappear on
/// logout and reappear when the user logs back in.
class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String? _activeUserId;
  bool _hasInitialized = false;

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  int get totalItemCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.lineTotal);

  double get deliveryFee => AppConstants.calculateDeliveryFee(subtotal);

  double get grandTotal => subtotal + deliveryFee;

  String _storageKeyForUser(String? userId) {
    if (userId == null || userId.isEmpty) {
      return AppConstants.prefCartJson;
    }
    return '${AppConstants.prefCartJson}_$userId';
  }

  Future<void> loadCart() async {
    await syncWithUser(_activeUserId);
  }

  /// Synchronizes the active cart with the current authenticated user ID
  /// (`null` for guest).
  Future<void> syncWithUser(String? newUserId) async {
    if (_hasInitialized && _activeUserId == newUserId) {
      return;
    }

    final previousUserId = _activeUserId;
    final wasInitialized = _hasInitialized;
    _hasInitialized = true;
    _activeUserId = newUserId;

    try {
      final prefs = await SharedPreferences.getInstance();

      // If switching away from an active session, save its current items first.
      if (wasInitialized && previousUserId != null) {
        await prefs.setString(
          _storageKeyForUser(previousUserId),
          jsonEncode(_items.map((i) => i.toJson()).toList()),
        );
      }

      // Preserve guest items when transitioning from guest -> logged-in user.
      final guestItemsToMerge = (wasInitialized &&
              previousUserId == null &&
              newUserId != null)
          ? List<CartItem>.from(_items)
          : const <CartItem>[];

      final savedItems = _decodeCartJson(
        prefs.getString(_storageKeyForUser(newUserId)),
      );

      // Guard against stale async completion if user changed again mid-await.
      if (_activeUserId != newUserId) return;

      _items
        ..clear()
        ..addAll(savedItems);

      if (guestItemsToMerge.isNotEmpty) {
        for (final guestItem in guestItemsToMerge) {
          _mergeItemIntoList(guestItem);
        }
        await prefs.remove(AppConstants.prefCartJson);
        await prefs.setString(
          _storageKeyForUser(newUserId),
          jsonEncode(_items.map((i) => i.toJson()).toList()),
        );
      }

      notifyListeners();
    } catch (_) {
      // Non-critical demo persistence.
    }
  }

  List<CartItem> _decodeCartJson(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList();
      }
    } catch (_) {
      // Ignore malformed persisted demo cart data.
    }
    return const [];
  }

  void _mergeItemIntoList(CartItem incoming) {
    final availableStock = incoming.maxAvailableStock;
    if (availableStock <= 0 || incoming.quantity <= 0) return;

    final existingIndex =
        _items.indexWhere((i) => i.lineKey == incoming.lineKey);
    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      final nextQty =
          (existing.quantity + incoming.quantity).clamp(1, availableStock);
      _items[existingIndex] = existing.copyWith(quantity: nextQty);
    } else {
      final clampedQty = incoming.quantity.clamp(1, availableStock);
      _items.add(incoming.copyWith(quantity: clampedQty));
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
      await prefs.setString(_storageKeyForUser(_activeUserId), encoded);
    } catch (_) {
      // Non-critical demo persistence.
    }
  }
}
