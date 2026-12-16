import 'address.dart';
import 'order_item.dart';

/// Static demo order status values used across models and the status stepper.
enum OrderStatus {
  placed('Placed'),
  confirmed('Confirmed'),
  outForDelivery('Out for Delivery'),
  delivered('Delivered');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromString(String value) {
    for (final status in OrderStatus.values) {
      if (status.label.toLowerCase() == value.trim().toLowerCase()) {
        return status;
      }
    }
    return OrderStatus.placed;
  }
}

/// Represents a demo customer order.
class Order {
  final String id;
  final DateTime createdAt;
  final OrderStatus status;
  final String paymentMethod;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final Address shippingAddress;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.createdAt,
    required this.status,
    required this.paymentMethod,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.shippingAddress,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map<String, dynamic>>()
            .map(OrderItem.fromJson)
            .toList()
        : <OrderItem>[];

    final parsedDate = DateTime.tryParse(
          (json['createdAt'] ?? '').toString(),
        ) ??
        DateTime.now();

    return Order(
      id: (json['id'] ?? '').toString(),
      createdAt: parsedDate,
      status: OrderStatus.fromString((json['status'] ?? 'Placed').toString()),
      paymentMethod: (json['paymentMethod'] ?? 'Cash on Delivery').toString(),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      shippingAddress: Address.fromJson(
        (json['shippingAddress'] as Map<String, dynamic>?) ?? const {},
      ),
      items: parsedItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'status': status.label,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'shippingAddress': shippingAddress.toJson(),
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}
