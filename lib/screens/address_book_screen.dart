import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/address.dart';
import '../providers/auth_provider.dart';
import '../widgets/empty_state.dart';

class AddressBookScreen extends StatelessWidget {
  const AddressBookScreen({super.key});

  Future<void> _showAddressForm(
    BuildContext context, {
    Address? existing,
  }) async {
    final auth = context.read<AuthProvider>();
    final formKey = GlobalKey<FormState>();
    final labelCtrl = TextEditingController(text: existing?.label ?? 'Home');
    final recipientCtrl = TextEditingController(
      text: existing?.recipientName ?? auth.currentUser?.name ?? '',
    );
    final phoneCtrl = TextEditingController(
      text: existing?.phone ?? auth.currentUser?.phone ?? '',
    );
    final streetCtrl = TextEditingController(text: existing?.street ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? 'Dhaka');
    final postalCtrl =
        TextEditingController(text: existing?.postalCode ?? '');
    bool makeDefault = existing?.isDefault ?? auth.addresses.isEmpty;

    final result = await showDialog<Address>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Address' : 'Edit Address'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: labelCtrl,
                    decoration: const InputDecoration(labelText: 'Label'),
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
                  const SizedBox(height: 6),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: makeDefault,
                    onChanged: (value) {
                      setDialogState(() => makeDefault = value ?? false);
                    },
                    title: const Text('Set as default address'),
                    controlAffinity: ListTileControlAffinity.leading,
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
                Navigator.of(context).pop(
                  Address(
                    id: existing?.id ??
                        'addr_${DateTime.now().millisecondsSinceEpoch}',
                    label: labelCtrl.text.trim(),
                    recipientName: recipientCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    street: streetCtrl.text.trim(),
                    city: cityCtrl.text.trim(),
                    postalCode: postalCtrl.text.trim(),
                    isDefault: makeDefault,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (result == null || !context.mounted) return;
    if (existing == null) {
      await auth.addAddress(result);
    } else {
      await auth.updateAddress(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final addresses = auth.addresses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Addresses'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddressForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
      body: addresses.isEmpty
          ? const EmptyState(
              icon: Icons.location_off_outlined,
              title: 'No saved addresses',
              subtitle: 'Tap "Add Address" to save a delivery address.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final addr = addresses[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              addr.label,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (addr.isDefault) ...[
                              const SizedBox(width: 8),
                              Chip(
                                label: const Text('Default'),
                                visualDensity: VisualDensity.compact,
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                              ),
                            ],
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              tooltip: 'Edit address',
                              onPressed: () =>
                                  _showAddressForm(context, existing: addr),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              tooltip: 'Remove address',
                              onPressed: () => auth.removeAddress(addr.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(addr.recipientName),
                        Text(addr.formattedAddress),
                        Text(addr.phone),
                        if (!addr.isDefault) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => auth.setDefaultAddress(addr.id),
                            child: const Text('Set as Default'),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
