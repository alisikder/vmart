import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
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
        title: const Text('Product details'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Material(
              color: theme.colorScheme.surfaceContainerLowest,
              shape: const CircleBorder(),
              child: IconButton(
                icon: Icon(
                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                  color: isWishlisted ? theme.colorScheme.primary : null,
                ),
                tooltip:
                    isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
                onPressed: () =>
                    context.read<WishlistProvider>().toggleWishlist(product.id),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
            children: [
              // Hero Image Card with Overlaid Origin & Verified Pills
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.15,
                    child: ProductImage(
                      imageUrl: product.imageUrl,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: OriginBadge(
                      originCountry: product.originCountry,
                      compact: true,
                    ),
                  ),
                  if (product.isAuthenticityVerified)
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLowest
                              .withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified,
                              size: 14,
                              color: theme.colorScheme.tertiary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Verified import',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.tertiary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Brand/Category + Stock Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${product.brand} · ${product.category}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    isInStock
                        ? 'In stock · $availableStock left'
                        : 'Out of stock',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isInStock
                          ? theme.colorScheme.tertiary
                          : theme.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Editorial Title
              Text(
                product.name,
                style: theme.textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),

              // Price + Selected Variant Label
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    CurrencyFormatter.formatBdt(currentPrice),
                    style: VMartTheme.monoStyle(
                      context,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_selectedVariant != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      _selectedVariant!.label,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),

              // Variant Selector
              if (product.variants.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Select pack size',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                VariantSelector(
                  variants: product.variants,
                  selectedVariant: _selectedVariant,
                  showPrices: true,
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

              // Provenance & Expiry Card
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (product.expiryNote != null &&
                        product.expiryNote!.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.event_available,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              product.expiryNote!,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                    Text(
                      product.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Floating Pill Add-to-Bag Bar
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Material(
                elevation: 6,
                color: theme.colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(9999),
                child: Padding(
                  padding: const EdgeInsets.all(8),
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
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: FilledButton(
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
                                          'Added $_quantity × ${product.name} to bag',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                }
                              : null,
                          child: Text(
                            isInStock
                                ? 'Add to bag · ${CurrencyFormatter.formatBdt(currentPrice * _quantity)}'
                                : 'Out of stock',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
