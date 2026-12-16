import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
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
          title: Text(existing == null ? 'Add new address' : 'Edit address'),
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (addresses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: EmptyState(
                icon: Icons.location_off_outlined,
                title: 'No saved addresses',
                subtitle: 'Tap "Add new address" below to save one.',
              ),
            )
          else
            ...addresses.map((addr) {
              final isDefault = addr.isDefault;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: theme.colorScheme.surfaceContainerLowest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: isDefault
                        ? BorderSide(
                            color: theme.colorScheme.primary,
                            width: 2,
                          )
                        : BorderSide.none,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              addr.label.toLowerCase().contains('office') ||
                                      addr.label.toLowerCase().contains('work')
                                  ? Icons.work_outline
                                  : Icons.home_outlined,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${addr.label} · ${addr.recipientName}',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            if (isDefault)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  'Default',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          addr.formattedAddress,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          addr.phone,
                          style: VMartTheme.monoStyle(
                            context,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (!isDefault)
                              TextButton(
                                onPressed: () =>
                                    auth.setDefaultAddress(addr.id),
                                child: const Text('Set default'),
                              ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              tooltip: 'Edit address',
                              onPressed: () =>
                                  _showAddressForm(context, existing: addr),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
                              tooltip: 'Remove address',
                              onPressed: () => auth.removeAddress(addr.id),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _showAddressForm(context),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Add new address'),
          ),
        ],
      ),
    );
  }
}
