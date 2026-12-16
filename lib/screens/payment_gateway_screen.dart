import 'package:flutter/material.dart';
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
        title: const Text('Mock Payment Gateway'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.science_outlined,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This is a simulated payment screen for UI demonstration only. No real card details are collected or charged.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Amount to Pay',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.formatBdt(amount),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(MockPaymentResult.success),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Simulate Payment Success'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(MockPaymentResult.failure),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              icon: const Icon(Icons.error_outline),
              label: const Text('Simulate Payment Failure'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(MockPaymentResult.cancelled),
              child: const Text('Cancel Payment'),
            ),
          ],
        ),
      ),
    );
  }
}
