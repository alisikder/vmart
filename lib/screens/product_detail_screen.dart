import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/origin_badge.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/variant_selector.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  ProductVariant? _selectedVariant;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    if (widget.product.variants.isNotEmpty) {
      _selectedVariant = widget.product.variants.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;
    final currentPrice = product.priceForVariant(_selectedVariant);
    final availableStock = product.stockForVariant(_selectedVariant);
    final isInStock = availableStock > 0;
    final isWishlisted = context.select<WishlistProvider, bool>(
      (w) => w.isWishlisted(product.id),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(product.brand),
        actions: [
          IconButton(
            icon: Icon(
              isWishlisted ? Icons.favorite : Icons.favorite_border,
              color: isWishlisted ? Colors.redAccent : null,
            ),
            tooltip: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
            onPressed: () =>
                context.read<WishlistProvider>().toggleWishlist(product.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          AspectRatio(
            aspectRatio: 1.2,
            child: ProductImage(
              imageUrl: product.imageUrl,
              width: double.infinity,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${product.brand} • ${product.category}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  product.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                OriginBadge(
                  originCountry: product.originCountry,
                  isAuthenticityVerified: product.isAuthenticityVerified,
                ),
                const SizedBox(height: 14),
                Text(
                  CurrencyFormatter.formatBdt(currentPrice),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      isInStock ? Icons.check_circle_outline : Icons.cancel_outlined,
                      size: 18,
                      color: isInStock ? Colors.green.shade700 : theme.colorScheme.error,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isInStock
                          ? 'In stock ($availableStock available)'
                          : 'Currently out of stock',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isInStock
                            ? Colors.green.shade700
                            : theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (product.expiryNote != null &&
                    product.expiryNote!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event_note_outlined, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            product.expiryNote!,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (product.variants.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    'Select Option',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  VariantSelector(
                    variants: product.variants,
                    selectedVariant: _selectedVariant,
                    onSelected: (variant) {
                      setState(() {
                        _selectedVariant = variant;
                        final newStock = product.stockForVariant(variant);
                        if (newStock > 0 && _quantity > newStock) {
                          _quantity = newStock;
                        } else if (newStock > 0 && _quantity < 1) {
                          _quantity = 1;
                        }
                      });
                    },
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'Description',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  product.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              if (isInStock) ...[
                QuantityStepper(
                  quantity: _quantity,
                  maxQuantity: availableStock,
                  onChanged: (value) {
                    setState(() {
                      _quantity = value < 1 ? 1 : value;
                    });
                  },
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: isInStock
                      ? () {
                          context.read<CartProvider>().addToCart(
                                product,
                                variant: _selectedVariant,
                                quantity: _quantity,
                              );
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Added $_quantity x ${product.name} to cart',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                        }
                      : null,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(isInStock ? 'Add to Cart' : 'Out of Stock'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
