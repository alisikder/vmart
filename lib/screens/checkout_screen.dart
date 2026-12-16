import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/address.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../utils/currency_formatter.dart';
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
        title: const Text('Add Demo Address'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: labelCtrl,
                  decoration: const InputDecoration(labelText: 'Label (e.g. Home)'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: recipientCtrl,
                  decoration: const InputDecoration(labelText: 'Recipient Name'),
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
                  decoration: const InputDecoration(labelText: 'Street Address'),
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
            child: const Text('Save'),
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
        const SnackBar(content: Text('Your cart is empty.')),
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
        final paymentResult = await Navigator.of(context).push<MockPaymentResult>(
          MaterialPageRoute(
            builder: (_) => PaymentGatewayScreen(amount: cart.grandTotal),
          ),
        );

        if (!mounted) return;

        if (paymentResult == MockPaymentResult.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Simulated payment failed. Your cart items were preserved.',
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
        title: const Text('Demo Checkout'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Delivery Address',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: _isSubmitting ? null : _showAddAddressDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add New'),
              ),
            ],
          ),
          if (addresses.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'No saved addresses yet. Tap "Add New" to enter a demo delivery address.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            RadioGroup<String>(
              groupValue: _selectedAddressId,
              onChanged: (value) {
                if (!_isSubmitting && value != null) {
                  setState(() => _selectedAddressId = value);
                }
              },
              child: Column(
                children: addresses.map((addr) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: RadioListTile<String>(
                      value: addr.id,
                      title: Text('${addr.label} — ${addr.recipientName}'),
                      subtitle: Text('${addr.formattedAddress}\n${addr.phone}'),
                      isThreeLine: true,
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Payment Method (Demo)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<String>(
              groupValue: _paymentMethod,
              onChanged: (value) {
                if (!_isSubmitting && value != null) {
                  setState(() => _paymentMethod = value);
                }
              },
              child: const Column(
                children: [
                  RadioListTile<String>(
                    value: 'Cash on Delivery',
                    title: Text('Cash on Delivery'),
                    subtitle: Text('Pay when your demo order arrives'),
                  ),
                  Divider(height: 1),
                  RadioListTile<String>(
                    value: 'Simulated Online Payment',
                    title: Text('Simulated Online Payment'),
                    subtitle: Text('Opens mock payment gateway (no real charge)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Order Items',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  ...cart.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.selectedVariant != null
                                  ? '${item.quantity}x ${item.product.name} (${item.selectedVariant!.label})'
                                  : '${item.quantity}x ${item.product.name}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            CurrencyFormatter.formatBdt(item.lineTotal),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal'),
                      Text(CurrencyFormatter.formatBdt(cart.subtotal)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Demo Delivery Fee'),
                      Text(CurrencyFormatter.formatBdt(cart.deliveryFee)),
                    ],
                  ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Grand Total',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatBdt(cart.grandTotal),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _isSubmitting ? null : _placeOrder,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    _paymentMethod == 'Simulated Online Payment'
                        ? 'Continue to Mock Payment'
                        : 'Place Demo Order',
                  ),
          ),
        ),
      ),
    );
  }
}
