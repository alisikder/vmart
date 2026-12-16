/// A selectable option for a product (e.g., weight, shade, or bottle size).
class ProductVariant {
  final String id;
  final String label;
  final double? price;
  final int? stock;

  const ProductVariant({
    required this.id,
    required this.label,
    this.price,
    this.stock,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble(),
      stock: (json['stock'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      if (price != null) 'price': price,
      if (stock != null) 'stock': stock,
    };
  }
}
