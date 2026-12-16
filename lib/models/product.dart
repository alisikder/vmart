import 'product_variant.dart';

/// Represents an imported retail product in the VMart catalogue.
class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final String originCountry;
  final double price;
  final int stock;
  final String description;
  final String? imageUrl;
  final String? expiryNote;
  final bool isAuthenticityVerified;
  final bool isFeatured;
  final List<ProductVariant> variants;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.originCountry,
    required this.price,
    required this.stock,
    required this.description,
    this.imageUrl,
    this.expiryNote,
    this.isAuthenticityVerified = false,
    this.isFeatured = false,
    this.variants = const [],
  });

  /// Returns the effective price for [variant], falling back to [price].
  double priceForVariant(ProductVariant? variant) {
    return variant?.price ?? price;
  }

  /// Returns the effective stock for [variant], falling back to [stock].
  int stockForVariant(ProductVariant? variant) {
    return variant?.stock ?? stock;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawVariants = json['variants'];
    final parsedVariants = rawVariants is List
        ? rawVariants
            .whereType<Map<String, dynamic>>()
            .map(ProductVariant.fromJson)
            .toList()
        : <ProductVariant>[];

    return Product(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      brand: (json['brand'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      originCountry: (json['originCountry'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      description: (json['description'] ?? '').toString(),
      imageUrl: json['imageUrl']?.toString(),
      expiryNote: json['expiryNote']?.toString(),
      isAuthenticityVerified: json['isAuthenticityVerified'] == true,
      isFeatured: json['isFeatured'] == true,
      variants: parsedVariants,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'originCountry': originCountry,
      'price': price,
      'stock': stock,
      'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (expiryNote != null) 'expiryNote': expiryNote,
      'isAuthenticityVerified': isAuthenticityVerified,
      'isFeatured': isFeatured,
      'variants': variants.map((v) => v.toJson()).toList(),
    };
  }
}
