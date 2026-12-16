import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../models/address.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/product_image.dart';
import 'order_confirmation_screen.dart';
import 'payment_gateway_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String? _selectedAddressId;
  String _paymentMethod = 'Cash on Delivery';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final defaultAddr = context.read<AuthProvider>().defaultAddress;
    _selectedAddressId = defaultAddr?.id;
  }

  Future<void> _showAddAddressDialog() async {
    final formKey = GlobalKey<FormState>();
    final labelCtrl = TextEditingController(text: 'Home');
    final recipientCtrl = TextEditingController(
      text: context.read<AuthProvider>().currentUser?.name ?? '',
    );
    final phoneCtrl = TextEditingController(
      text: context.read<AuthProvider>().currentUser?.phone ?? '',
    );
    final streetCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'Dhaka');
    final postalCtrl = TextEditingController();

    final created = await showDialog<Address>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add demo address'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: labelCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Label (e.g. Home)'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: recipientCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Recipient Name'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: streetCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Street Address'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: cityCtrl,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: postalCtrl,
                  decoration: const InputDecoration(labelText: 'Postal Code'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final address = Address(
                id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
                label: labelCtrl.text.trim(),
                recipientName: recipientCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                street: streetCtrl.text.trim(),
                city: cityCtrl.text.trim(),
                postalCode: postalCtrl.text.trim(),
                isDefault: false,
              );
              Navigator.of(context).pop(address);
            },
            child: const Text('Save demo address'),
          ),
        ],
      ),
    );

    if (created != null && mounted) {
      await context.read<AuthProvider>().addAddress(created);
      setState(() {
        _selectedAddressId = created.id;
      });
    }
  }

  Future<void> _placeOrder() async {
    if (_isSubmitting) return;

    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();
    final orderProvider = context.read<OrderProvider>();

    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your bag is empty.')),
      );
      return;
    }

    Address? selectedAddress;
    for (final addr in auth.addresses) {
      if (addr.id == _selectedAddressId) {
        selectedAddress = addr;
        break;
      }
    }
    selectedAddress ??= auth.defaultAddress;

    if (selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add and select a delivery address.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (_paymentMethod == 'Simulated Online Payment') {
        final paymentResult =
            await Navigator.of(context).push<MockPaymentResult>(
          MaterialPageRoute(
            builder: (_) => PaymentGatewayScreen(amount: cart.grandTotal),
          ),
        );

        if (!mounted) return;

        if (paymentResult == MockPaymentResult.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Simulated payment failed. Your bag items were preserved.',
              ),
            ),
          );
          return;
        }

        if (paymentResult != MockPaymentResult.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment cancelled. No order was created.'),
            ),
          );
          return;
        }
      }

      final createdOrder = await orderProvider.placeOrder(
        items: cart.items,
        shippingAddress: selectedAddress,
        paymentMethod: _paymentMethod,
        subtotal: cart.subtotal,
        deliveryFee: cart.deliveryFee,
        total: cart.grandTotal,
      );

      if (!mounted) return;

      if (createdOrder == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              orderProvider.errorMessage ?? 'Could not create demo order.',
            ),
          ),
        );
        return;
      }

      cart.clearCart();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(order: createdOrder),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final addresses = auth.addresses;

    if (_selectedAddressId == null && addresses.isNotEmpty) {
      _selectedAddressId = auth.defaultAddress?.id;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Delivery address',
                style: theme.textTheme.headlineMedium,
              ),
              TextButton.icon(
                onPressed: _isSubmitting ? null : _showAddAddressDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add new'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (addresses.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No saved addresses yet. Tap "Add new" to enter a demo delivery address.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...addresses.map((addr) {
              final isSelected = addr.id == _selectedAddressId;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: theme.colorScheme.surfaceContainerLowest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: isSelected
                        ? BorderSide(
                            color: theme.colorScheme.primary,
                            width: 2,
                          )
                        : BorderSide.none,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _isSubmitting
                        ? null
                        : () => setState(() => _selectedAddressId = addr.id),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '${addr.label} · ${addr.recipientName}',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    if (addr.isDefault) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme
                                              .colorScheme.surfaceContainerHigh,
                                          borderRadius:
                                              BorderRadius.circular(9999),
                                        ),
                                        child: Text(
                                          'Default',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  addr.formattedAddress,
                                  style: theme.textTheme.bodySmall,
                                ),
                                Text(
                                  addr.phone,
                                  style: VMartTheme.monoStyle(
                                    context,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

          const SizedBox(height: 16),
          Text(
            'Order items',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: cart.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        ProductImage(
                          imageUrl: item.product.imageUrl,
                          width: 48,
                          height: 48,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                item.selectedVariant != null
                                    ? '${item.selectedVariant!.label} · Qty ${item.quantity}'
                                    : 'Qty ${item.quantity}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          CurrencyFormatter.formatBdt(item.lineTotal),
                          style: VMartTheme.monoStyle(context, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 16),
          Text(
            'Payment method',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          _PaymentOptionCard(
            icon: Icons.payments_outlined,
            title: 'Cash on Delivery',
            subtitle: 'Pay when your demo order arrives',
            isSelected: _paymentMethod == 'Cash on Delivery',
            onTap: _isSubmitting
                ? null
                : () => setState(() => _paymentMethod = 'Cash on Delivery'),
          ),
          const SizedBox(height: 10),
          _PaymentOptionCard(
            icon: Icons.credit_card_outlined,
            title: 'Online Payment (Demo)',
            subtitle: 'Opens simulated payment gateway (no real charge)',
            isSelected: _paymentMethod == 'Simulated Online Payment',
            onTap: _isSubmitting
                ? null
                : () => setState(
                      () => _paymentMethod = 'Simulated Online Payment',
                    ),
          ),

          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatBdt(cart.subtotal),
                      style: VMartTheme.monoStyle(context, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Standard Dhaka delivery',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatBdt(cart.deliveryFee),
                      style: VMartTheme.monoStyle(context, fontSize: 14),
                    ),
                  ],
                ),
                const Divider(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: theme.textTheme.titleMedium),
                    Text(
                      CurrencyFormatter.formatBdt(cart.grandTotal),
                      style: VMartTheme.monoStyle(
                        context,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _isSubmitting ? null : _placeOrder,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _paymentMethod == 'Simulated Online Payment'
                              ? 'Continue to demo payment · ${CurrencyFormatter.formatBdt(cart.grandTotal)}'
                              : 'Place demo order · ${CurrencyFormatter.formatBdt(cart.grandTotal)}',
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback? onTap;

  const _PaymentOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isSelected
            ? BorderSide(color: theme.colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.surfaceContainerLow,
                child: Icon(icon, color: theme.colorScheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
