/// An itemized product line within a placed order.
class OrderItem {
  final String productId;
  final String productName;
  final String? variantLabel;
  final double unitPrice;
  final int quantity;
  final double lineTotal;

  const OrderItem({
    required this.productId,
    required this.productName,
    this.variantLabel,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final unitPrice = (json['unitPrice'] as num?)?.toDouble() ?? 0.0;
    final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
    final lineTotal =
        (json['lineTotal'] as num?)?.toDouble() ?? (unitPrice * quantity);

    return OrderItem(
      productId: (json['productId'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      variantLabel: json['variantLabel']?.toString(),
      unitPrice: unitPrice,
      quantity: quantity,
      lineTotal: lineTotal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      if (variantLabel != null) 'variantLabel': variantLabel,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'lineTotal': lineTotal,
    };
  }
}
