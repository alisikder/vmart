import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constants.dart';

/// Manages locally saved wishlist product IDs.
class WishlistProvider extends ChangeNotifier {
  final Set<String> _savedIds = {};

  Set<String> get savedProductIds => Set.unmodifiable(_savedIds);

  bool isWishlisted(String productId) => _savedIds.contains(productId);

  Future<void> loadWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(AppConstants.prefWishlistIds);
      if (list != null) {
        _savedIds
          ..clear()
          ..addAll(list);
        notifyListeners();
      }
    } catch (_) {
      // Non-critical demo persistence.
    }
  }

  void toggleWishlist(String productId) {
    if (_savedIds.contains(productId)) {
      _savedIds.remove(productId);
    } else {
      _savedIds.add(productId);
    }
    notifyListeners();
    _persistWishlist();
  }

  void removeFromWishlist(String productId) {
    if (_savedIds.remove(productId)) {
      notifyListeners();
      _persistWishlist();
    }
  }

  Future<void> _persistWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        AppConstants.prefWishlistIds,
        _savedIds.toList(),
      );
    } catch (_) {
      // Non-critical demo persistence.
    }
  }
}
