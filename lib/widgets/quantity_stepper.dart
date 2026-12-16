import 'package:flutter/material.dart';
import '../app/theme.dart';

class QuantityStepper extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final ValueChanged<int> onChanged;
  final bool compact;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.maxQuantity,
    required this.onChanged,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconSize = compact ? 16.0 : 18.0;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(9999),
      ),
      padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.remove, size: iconSize),
            visualDensity: VisualDensity.compact,
            constraints: BoxConstraints.tightFor(
              width: compact ? 30 : 34,
              height: compact ? 30 : 34,
            ),
            padding: EdgeInsets.zero,
            onPressed: quantity > 0 ? () => onChanged(quantity - 1) : null,
            tooltip: 'Decrease quantity',
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 10),
            child: Text(
              '$quantity',
              style: VMartTheme.monoStyle(
                context,
                fontSize: compact ? 13 : 14,
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.add, size: iconSize),
            visualDensity: VisualDensity.compact,
            constraints: BoxConstraints.tightFor(
              width: compact ? 30 : 34,
              height: compact ? 30 : 34,
            ),
            padding: EdgeInsets.zero,
            onPressed:
                quantity < maxQuantity ? () => onChanged(quantity + 1) : null,
            tooltip: 'Increase quantity',
          ),
        ],
      ),
    );
  }
}
