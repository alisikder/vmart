import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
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
                'Sign in with a demo account to continue to checkout. Your cart items will be kept.',
          ),
        ),
      );
      if (loggedIn != true || !context.mounted) {
        return;
      }
    }

    // Phase 5 will replace this placeholder with CheckoutScreen.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signed in! Checkout flow is coming in Phase 5.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartProvider>();

    if (cart.isEmpty) {
      return EmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'Your cart is empty',
        subtitle: 'Browse imported chocolates, skincare, and cosmetics to add items.',
        actionLabel: onBrowsePressed != null ? 'Browse Shop' : null,
        onAction: onBrowsePressed,
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cart.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = cart.items[index];
              final maxStock = item.maxAvailableStock > 0
                  ? item.maxAvailableStock
                  : item.quantity;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductImage(
                        imageUrl: item.product.imageUrl,
                        width: 76,
                        height: 76,
                        borderRadius: BorderRadius.circular(8),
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
                                  child: Text(
                                    item.product.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20),
                                  tooltip: 'Remove item',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      cart.removeItem(item.lineKey),
                                ),
                              ],
                            ),
                            if (item.selectedVariant != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Option: ${item.selectedVariant!.label}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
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
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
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
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SummaryRow(
                  label: 'Subtotal',
                  value: CurrencyFormatter.formatBdt(cart.subtotal),
                ),
                const SizedBox(height: 6),
                _SummaryRow(
                  label: 'Demo Delivery Fee',
                  value: CurrencyFormatter.formatBdt(cart.deliveryFee),
                ),
                const Divider(height: 18),
                _SummaryRow(
                  label: 'Grand Total',
                  value: CurrencyFormatter.formatBdt(cart.grandTotal),
                  isEmphasis: true,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _handleProceedToCheckout(context),
                    child: const Text('Proceed to Checkout'),
                  ),
                ),
              ],
            ),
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
    final style = isEmphasis
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.bodyMedium;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
