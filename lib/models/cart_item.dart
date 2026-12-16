import 'product.dart';
import 'product_variant.dart';

/// A single line item in the shopping cart, keyed by product + variant.
class CartItem {
  final Product product;
  final ProductVariant? selectedVariant;
  final int quantity;

  const CartItem({
    required this.product,
    this.selectedVariant,
    required this.quantity,
  });

  /// Unique key distinguishing the same product with different variants.
  String get lineKey => '${product.id}_${selectedVariant?.id ?? 'default'}';

  double get unitPrice => product.priceForVariant(selectedVariant);

  double get lineTotal => unitPrice * quantity;

  int get maxAvailableStock => product.stockForVariant(selectedVariant);

  CartItem copyWith({
    Product? product,
    ProductVariant? selectedVariant,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      selectedVariant: selectedVariant ?? this.selectedVariant,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final variantJson = json['selectedVariant'];
    return CartItem(
      product: Product.fromJson(
        (json['product'] as Map<String, dynamic>?) ?? const {},
      ),
      selectedVariant: variantJson is Map<String, dynamic>
          ? ProductVariant.fromJson(variantJson)
          : null,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      if (selectedVariant != null) 'selectedVariant': selectedVariant!.toJson(),
      'quantity': quantity,
    };
  }
}
