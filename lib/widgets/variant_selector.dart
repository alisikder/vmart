import 'package:flutter/material.dart';
import '../models/product_variant.dart';
import '../utils/currency_formatter.dart';

class VariantSelector extends StatelessWidget {
  final List<ProductVariant> variants;
  final ProductVariant? selectedVariant;
  final ValueChanged<ProductVariant> onSelected;
  final bool showPrices;

  const VariantSelector({
    super.key,
    required this.variants,
    required this.selectedVariant,
    required this.onSelected,
    this.showPrices = false,
  });

  @override
  Widget build(BuildContext context) {
    if (variants.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: variants.map((variant) {
        final isSelected = selectedVariant?.id == variant.id;
        final label = (showPrices && variant.price != null)
            ? '${variant.label} · ${CurrencyFormatter.formatBdt(variant.price!)}'
            : variant.label;

        return ChoiceChip(
          label: Text(label),
          selected: isSelected,
          showCheckmark: false,
          backgroundColor: theme.colorScheme.surfaceContainerLowest,
          selectedColor: theme.colorScheme.primary,
          labelStyle: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface,
          ),
          onSelected: (_) => onSelected(variant),
        );
      }).toList(),
    );
  }
}
