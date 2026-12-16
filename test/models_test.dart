import 'package:flutter_test/flutter_test.dart';
import 'package:vmart/models/order.dart';
import 'package:vmart/models/product.dart';
import 'package:vmart/models/product_variant.dart';
import 'package:vmart/models/user.dart';

void main() {
  group('Model parsing and fallbacks', () {
    test('Product parses valid JSON and variant price/stock fallbacks', () {
      final product = Product.fromJson({
        'id': 'p1',
        'name': 'Swiss Dark Chocolate',
        'brand': 'Lindt',
        'category': 'Chocolates',
        'originCountry': 'Switzerland',
        'price': 680,
        'stock': 15,
        'description': 'Rich dark chocolate',
        'isAuthenticityVerified': true,
        'variants': [
          {'id': 'v1', 'label': '100g', 'price': 680, 'stock': 10},
          {'id': 'v2', 'label': '200g'},
        ],
      });

      expect(product.id, 'p1');
      expect(product.variants.length, 2);
      expect(product.priceForVariant(product.variants[0]), 680.0);
      expect(product.stockForVariant(product.variants[0]), 10);
      // Falls back to parent product price/stock when variant omits them.
      expect(product.priceForVariant(product.variants[1]), 680.0);
      expect(product.stockForVariant(product.variants[1]), 15);
    });

    test('Product handles missing optional fields safely', () {
      final product = Product.fromJson({'id': 'p2', 'name': 'Basic Item'});
      expect(product.brand, '');
      expect(product.price, 0.0);
      expect(product.stock, 0);
      expect(product.imageUrl, isNull);
      expect(product.expiryNote, isNull);
      expect(product.isAuthenticityVerified, isFalse);
      expect(product.variants, isEmpty);
    });

    test('User and Order parse cleanly', () {
      final user = User.fromJson({
        'id': 'u1',
        'name': 'Test Customer',
        'email': 'test@vmart.com',
        'phone': '01700000000',
        'addresses': [
          {
            'id': 'a1',
            'label': 'Home',
            'recipientName': 'Test Customer',
            'phone': '01700000000',
            'street': 'Road 1',
            'city': 'Dhaka',
            'postalCode': '1205',
            'isDefault': true,
          },
        ],
      });

      expect(user.addresses.length, 1);
      expect(user.addresses.first.isDefault, isTrue);

      final order = Order.fromJson({
        'id': 'ORD-1',
        'createdAt': '2026-12-01T10:00:00Z',
        'status': 'Out for Delivery',
        'paymentMethod': 'Cash on Delivery',
        'subtotal': 1000,
        'deliveryFee': 80,
        'total': 1080,
        'shippingAddress': user.addresses.first.toJson(),
        'items': [
          {
            'productId': 'p1',
            'productName': 'Swiss Dark Chocolate',
            'variantLabel': '100g',
            'unitPrice': 500,
            'quantity': 2,
          },
        ],
      });

      expect(order.status, OrderStatus.outForDelivery);
      expect(order.items.first.lineTotal, 1000.0);
    });

    test('ProductVariant round-trips through toJson', () {
      const variant = ProductVariant(id: 'v1', label: '50ml', price: 1200);
      final roundTripped = ProductVariant.fromJson(variant.toJson());
      expect(roundTripped.id, 'v1');
      expect(roundTripped.label, '50ml');
      expect(roundTripped.price, 1200.0);
      expect(roundTripped.stock, isNull);
    });
  });
}
