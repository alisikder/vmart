import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../providers/wishlist_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_view.dart';
import '../widgets/origin_badge.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onViewBag;

  const HomeScreen({super.key, this.onViewBag});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedOrigin = 'All origins';

  void _openProductDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  void _quickAdd(Product product) {
    context.read<CartProvider>().addToCart(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added ${product.name} to bag'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productProvider = context.watch<ProductProvider>();
    final cart = context.watch<CartProvider>();

    if (productProvider.isLoading && productProvider.products.isEmpty) {
      return const LoadingView(message: 'Loading imported atelier...');
    }

    if (productProvider.errorMessage != null &&
        productProvider.products.isEmpty) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load catalogue',
        subtitle: productProvider.errorMessage!,
        actionLabel: 'Retry',
        onAction: () => productProvider.loadProducts(forceRefresh: true),
      );
    }

    final allProducts = productProvider.products;
    final origins = [
      'All origins',
      ...productProvider.availableOrigins.where((o) => o != 'All'),
    ];
    final filteredProducts = _selectedOrigin == 'All origins'
        ? allProducts
        : allProducts
            .where((p) => p.originCountry == _selectedOrigin)
            .toList();

    final spotlightProduct = filteredProducts.isNotEmpty
        ? filteredProducts.firstWhere(
            (p) => p.isFeatured && p.stock > 0,
            orElse: () => filteredProducts.first,
          )
        : null;
    final gridProducts = spotlightProduct == null
        ? const <Product>[]
        : filteredProducts.where((p) => p.id != spotlightProduct.id).toList();

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () => productProvider.loadProducts(forceRefresh: true),
          child: CustomScrollView(
            slivers: [
              // Editorial Origin Hero
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Container(
                    height: 212,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: theme.colorScheme.inverseSurface,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (allProducts.isNotEmpty)
                          ProductImage(
                            imageUrl: allProducts.first.imageUrl,
                            fit: BoxFit.cover,
                          ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                theme.colorScheme.inverseSurface
                                    .withValues(alpha: 0.95),
                                theme.colorScheme.inverseSurface
                                    .withValues(alpha: 0.72),
                                theme.colorScheme.inverseSurface
                                    .withValues(alpha: 0.22),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerLowest
                                      .withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      size: 14,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Fresh Air-Freighted Batch',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Swiss Cocoa & Seoul Glow',
                                style: VMartTheme.displayStyle(
                                  context,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onPrimary,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Small-batch pralines, snail mucin essences, and Parisian lip tints curated for Dhaka.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onInverseSurface,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Curated by Origin Strip
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Curated by origin',
                            style: theme.textTheme.headlineMedium,
                          ),
                          Text(
                            '${origins.length - 1} countries',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: origins.map((origin) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: CategoryChip(
                                label: origin,
                                isSelected: _selectedOrigin == origin,
                                onTap: () {
                                  setState(() => _selectedOrigin = origin);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Atelier Picks Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "This week's atelier picks",
                        style: theme.textTheme.headlineMedium,
                      ),
                      Text(
                        '${filteredProducts.length} items',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),

              // Wide Spotlight Card
              if (spotlightProduct != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: _WideSpotlightCard(
                      product: spotlightProduct,
                      onTap: () => _openProductDetail(spotlightProduct),
                      onAdd: spotlightProduct.stock > 0
                          ? () => _quickAdd(spotlightProduct)
                          : null,
                    ),
                  ),
                ),

              // 2-Column Atelier Grid
              if (gridProducts.isEmpty && spotlightProduct == null)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.public_off,
                    title: 'No imports from this origin',
                    subtitle: 'Try selecting another origin chip above.',
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    cart.totalItemCount > 0 ? 96 : 28,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = gridProducts[index];
                        return ProductCard(
                          product: product,
                          onTap: () => _openProductDetail(product),
                          onQuickAdd: product.stock > 0
                              ? () => _quickAdd(product)
                              : null,
                        );
                      },
                      childCount: gridProducts.length,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Floating Dark Inverse Cart Summary Pill
        if (cart.totalItemCount > 0)
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Material(
              elevation: 6,
              color: theme.colorScheme.inverseSurface,
              borderRadius: BorderRadius.circular(9999),
              child: InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: widget.onViewBag,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.shopping_bag_outlined,
                        color: theme.colorScheme.inversePrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${cart.totalItemCount} item(s) · ${CurrencyFormatter.formatBdt(cart.subtotal)}',
                          style: VMartTheme.monoStyle(
                            context,
                            fontSize: 13,
                            color: theme.colorScheme.onInverseSurface,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          'View bag',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w700,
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
    );
  }
}

class _WideSpotlightCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  const _WideSpotlightCard({
    required this.product,
    required this.onTap,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWishlisted = context.select<WishlistProvider, bool>(
      (w) => w.isWishlisted(product.id),
    );
    final variantLabel = product.variants.isNotEmpty
        ? product.variants.first.label
        : product.category;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Stack(
                children: [
                  ProductImage(
                    imageUrl: product.imageUrl,
                    width: 108,
                    height: 108,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: theme.colorScheme.surfaceContainerLowest
                          .withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context
                            .read<WishlistProvider>()
                            .toggleWishlist(product.id),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(
                            isWishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 16,
                            color: isWishlisted
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: OriginBadge(
                            originCountry: product.originCountry,
                            compact: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          product.stock > 0 ? 'In stock' : 'Out of stock',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: product.stock > 0
                                ? theme.colorScheme.tertiary
                                : theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.expiryNote != null
                          ? '$variantLabel · ${product.expiryNote}'
                          : variantLabel,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          CurrencyFormatter.formatBdt(product.price),
                          style: VMartTheme.monoStyle(context, fontSize: 15),
                        ),
                        if (onAdd != null)
                          FilledButton.icon(
                            onPressed: onAdd,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
