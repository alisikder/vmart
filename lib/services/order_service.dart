import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';

/// Mock order service backed by demo_user.json and an in-memory session list.
/// Replace with Dio HTTP calls when the backend API is ready.
class OrderService {
  static const String _demoUserAssetPath = 'assets/data/demo_user.json';
  List<Order>? _orders;

  Future<void> _ensureSeeded() async {
    if (_orders != null) return;

    final rawJson = await rootBundle.loadString(_demoUserAssetPath);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid demo_user.json format');
    }

    final rawOrders = decoded['orders'];
    _orders = rawOrders is List
        ? rawOrders
            .whereType<Map<String, dynamic>>()
            .map(Order.fromJson)
            .toList()
        : <Order>[];
  }

  Future<List<Order>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _ensureSeeded();
    final sorted = List<Order>.from(_orders!)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<Order>.unmodifiable(sorted);
  }

  Future<Order?> getOrderById(String id) async {
    final orders = await getOrders();
    for (final order in orders) {
      if (order.id == id) {
        return order;
      }
    }
    return null;
  }

  Future<Order> createOrder({
    required List<CartItem> items,
    required Address shippingAddress,
    required String paymentMethod,
    required double subtotal,
    required double deliveryFee,
    required double total,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _ensureSeeded();

    if (items.isEmpty) {
      throw Exception('Cannot create an order with an empty cart.');
    }

    final orderItems = items
        .map(
          (cartItem) => OrderItem(
            productId: cartItem.product.id,
            productName: cartItem.product.name,
            variantLabel: cartItem.selectedVariant?.label,
            unitPrice: cartItem.unitPrice,
            quantity: cartItem.quantity,
            lineTotal: cartItem.lineTotal,
          ),
        )
        .toList();

    final newOrder = Order(
      id: 'ORD-${DateTime.now().year}-${1000 + _orders!.length + 1}',
      createdAt: DateTime.now(),
      status: OrderStatus.placed,
      paymentMethod: paymentMethod,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: total,
      shippingAddress: shippingAddress,
      items: orderItems,
    );

    _orders!.insert(0, newOrder);
    return newOrder;
  }
}
