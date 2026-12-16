import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vmart/models/address.dart';
import 'package:vmart/models/cart_item.dart';
import 'package:vmart/services/auth_service.dart';
import 'package:vmart/services/order_service.dart';
import 'package:vmart/services/product_service.dart';
import 'package:vmart/utils/app_constants.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ProductService loads demo products from bundled JSON', () async {
    final service = ProductService();
    final products = await service.getProducts();
    expect(products.length, greaterThanOrEqualTo(10));

    final first = await service.getProductById(products.first.id);
    expect(first?.id, products.first.id);
  });

  test('AuthService logs in with demo credentials and rejects invalid ones',
      () async {
    final auth = AuthService();

    final user = await auth.login(
      AppConstants.demoCustomerEmail,
      AppConstants.demoCustomerPassword,
    );
    expect(user.email, AppConstants.demoCustomerEmail);
    expect(user.addresses, isNotEmpty);

    expect(
      () => auth.login('wrong@vmart.com', 'badpass'),
      throwsException,
    );
  });

  test('OrderService loads demo orders and creates a new order', () async {
    final products = await ProductService().getProducts();
    final orderService = OrderService();

    final initialOrders = await orderService.getOrders();
    expect(initialOrders.length, 2);

    const address = Address(
      id: 'addr_test',
      label: 'Home',
      recipientName: 'Nadia Rahman',
      phone: '+880 1711-000123',
      street: 'House 14, Road 6',
      city: 'Dhaka',
      postalCode: '1205',
      isDefault: true,
    );

    final created = await orderService.createOrder(
      items: [
        CartItem(
          product: products.first,
          selectedVariant: products.first.variants.first,
          quantity: 1,
        ),
      ],
      shippingAddress: address,
      paymentMethod: 'Cash on Delivery',
      subtotal: 680,
      deliveryFee: 80,
      total: 760,
    );

    expect(created.id, startsWith('ORD-'));
    final updatedOrders = await orderService.getOrders();
    expect(updatedOrders.length, 3);
  });
}
