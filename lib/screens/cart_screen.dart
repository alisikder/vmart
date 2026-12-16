import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import 'checkout_screen.dart';
import 'login_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback? onBrowsePressed;

  const CartScreen({super.key, this.onBrowsePressed});

  Future<void> _handleProceedToCheckout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      final loggedIn = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(
            reasonMessage:
                'Sign in with a demo account to continue to checkout. Your bag items will be kept.',
          ),
        ),
      );
      if (loggedIn != true || !context.mounted) {
        return;
      }
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CheckoutScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartProvider>();
    final isLoggedIn = context.select<AuthProvider, bool>((a) => a.isLoggedIn);

    if (cart.isEmpty) {
      return EmptyState(
        icon: Icons.shopping_bag_outlined,
        title: 'Your bag is empty',
        subtitle:
            'Explore imported chocolates, skincare, and cosmetics to fill your bag.',
        actionLabel: onBrowsePressed != null ? 'Browse boutique' : null,
        onAction: onBrowsePressed,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'Your Bag',
              style: theme.textTheme.headlineLarge,
            ),
            TextButton(
              onPressed: cart.clearCart,
              child: const Text('Clear bag'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...cart.items.map((item) {
          final maxStock = item.maxAvailableStock > 0
              ? item.maxAvailableStock
              : item.quantity;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductImage(
                      imageUrl: item.product.imageUrl,
                      width: 80,
                      height: 80,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.selectedVariant != null
                                          ? '${item.product.originCountry} · ${item.selectedVariant!.label}'
                                          : item.product.originCountry,
                                      style: theme.textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.product.name,
                                      style: theme.textTheme.titleSmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                tooltip: 'Remove item',
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    cart.removeItem(item.lineKey),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              QuantityStepper(
                                quantity: item.quantity,
                                maxQuantity: maxStock,
                                compact: true,
                                onChanged: (qty) =>
                                    cart.updateQuantity(item.lineKey, qty),
                              ),
                              Text(
                                CurrencyFormatter.formatBdt(item.lineTotal),
                                style: VMartTheme.monoStyle(
                                  context,
                                  fontSize: 14,
                                  color: theme.colorScheme.onSurface,
                                ),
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
        }),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryRow(
                label: 'Subtotal',
                value: CurrencyFormatter.formatBdt(cart.subtotal),
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Standard Dhaka delivery',
                value: CurrencyFormatter.formatBdt(cart.deliveryFee),
              ),
              const Divider(height: 22),
              _SummaryRow(
                label: 'Total',
                value: CurrencyFormatter.formatBdt(cart.grandTotal),
                isEmphasis: true,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _handleProceedToCheckout(context),
                child: const Text('Proceed to checkout'),
              ),
              if (!isLoggedIn) ...[
                const SizedBox(height: 10),
                Text(
                  'Guest bag is preserved if you sign in or register at checkout.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isEmphasis;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isEmphasis = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isEmphasis
              ? theme.textTheme.titleMedium
              : theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
        ),
        Text(
          value,
          style: VMartTheme.monoStyle(
            context,
            fontSize: isEmphasis ? 16 : 14,
            fontWeight: isEmphasis ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
