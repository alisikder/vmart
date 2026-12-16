import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vmart/models/product.dart';
import 'package:vmart/models/product_variant.dart';
import 'package:vmart/providers/cart_provider.dart';
import 'package:vmart/utils/app_constants.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const variantA =
      ProductVariant(id: 'v_100g', label: '100g', price: 680, stock: 5);
  const variantB =
      ProductVariant(id: 'v_200g', label: '200g', price: 1290, stock: 3);

  const product = Product(
    id: 'prod_1',
    name: 'Lindt Excellence',
    brand: 'Lindt',
    category: 'Chocolates',
    originCountry: 'Switzerland',
    price: 680,
    stock: 8,
    description: 'Dark chocolate',
    variants: [variantA, variantB],
  );

  test('Different variants are stored as separate cart lines', () {
    final cart = CartProvider();
    cart.addToCart(product, variant: variantA, quantity: 2);
    cart.addToCart(product, variant: variantB, quantity: 1);

    expect(cart.items.length, 2);
    expect(cart.totalItemCount, 3);
    expect(cart.subtotal, (680 * 2) + 1290);
    expect(cart.deliveryFee, AppConstants.demoDeliveryFee);
    expect(cart.grandTotal, cart.subtotal + AppConstants.demoDeliveryFee);
  });

  test('Updating quantity clamps to stock and removes at 0', () {
    final cart = CartProvider();
    cart.addToCart(product, variant: variantA, quantity: 1);
    final key = cart.items.first.lineKey;

    cart.updateQuantity(key, 99);
    expect(cart.items.first.quantity, 5);

    cart.updateQuantity(key, 0);
    expect(cart.isEmpty, isTrue);
    expect(cart.deliveryFee, 0.0);
    expect(cart.grandTotal, 0.0);
  });

  test('User cart disappears on logout and reappears on login', () async {
    final cart = CartProvider();
    await cart.syncWithUser('cust_demo_001');

    cart.addToCart(product, variant: variantA, quantity: 2);
    await Future<void>.delayed(Duration.zero);
    expect(cart.totalItemCount, 2);

    // Logout -> switches to guest cart (empty)
    await cart.syncWithUser(null);
    expect(cart.isEmpty, isTrue);
    expect(cart.totalItemCount, 0);

    // Log back in -> user's saved cart items reappear
    await cart.syncWithUser('cust_demo_001');
    expect(cart.items.length, 1);
    expect(cart.totalItemCount, 2);
    expect(cart.items.first.selectedVariant?.id, variantA.id);
  });

  test('Guest cart items are preserved and merged when logging in', () async {
    final cart = CartProvider();
    await cart.syncWithUser(null);

    cart.addToCart(product, variant: variantB, quantity: 1);
    expect(cart.totalItemCount, 1);

    await cart.syncWithUser('cust_demo_001');
    expect(cart.items.length, 1);
    expect(cart.items.first.selectedVariant?.id, variantB.id);

    // Logging out clears the active cart since guest items were moved to user
    await cart.syncWithUser(null);
    expect(cart.isEmpty, isTrue);
  });
}
