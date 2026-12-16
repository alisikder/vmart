/// Central application constants and demo configuration.
class AppConstants {
  AppConstants._();

  static const String appName = 'VMart';
  static const String demoTagline = 'Imported Chocolates, Skincare & Cosmetics';

  /// Central demo delivery fee rule (in BDT).
  static const double demoDeliveryFee = 80.0;

  static double calculateDeliveryFee(double subtotal) {
    return subtotal > 0 ? demoDeliveryFee : 0.0;
  }

  /// Demo credentials for the "Use Demo Customer" helper.
  /// For UI demonstration only — not real authentication.
  static const String demoCustomerEmail = 'demo@vmart.com';
  static const String demoCustomerPassword = 'password123';

  static const List<String> productCategories = [
    'All',
    'Chocolates',
    'Skincare',
    'Cosmetics',
  ];

  /// SharedPreferences keys for non-sensitive demo state.
  static const String prefIsDemoLoggedIn = 'demo_is_logged_in';
  static const String prefDemoUserJson = 'demo_user_json';
  static const String prefWishlistIds = 'demo_wishlist_ids';
  static const String prefCartJson = 'demo_cart_json';
}
