import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../utils/currency_formatter.dart';

enum MockPaymentResult {
  success,
  failure,
  cancelled,
}

/// Simulated payment gateway screen for demo purposes only.
/// Does not collect or process any real card or payment credentials.
class PaymentGatewayScreen extends StatelessWidget {
  final double amount;

  const PaymentGatewayScreen({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mock Payment'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.science_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Simulated payment gateway',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'For UI demonstration only. No real card details are collected or charged.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Text(
                      'VMart Imported Atelier',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      CurrencyFormatter.formatBdt(amount),
                      style: VMartTheme.monoStyle(
                        context,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Text(
                        'Demo checkout session',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(MockPaymentResult.success),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Simulate payment success'),
            ),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              onPressed: () =>
                  Navigator.of(context).pop(MockPaymentResult.failure),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.errorContainer,
                foregroundColor: theme.colorScheme.onErrorContainer,
              ),
              icon: const Icon(Icons.error_outline),
              label: const Text('Simulate payment failure'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(MockPaymentResult.cancelled),
              child: const Text('Cancel payment'),
            ),
          ],
        ),
      ),
    );
  }
}
