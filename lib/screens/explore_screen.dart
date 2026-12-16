import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../utils/app_constants.dart';
import '../utils/currency_formatter.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_view.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedOrigin = 'All';
  double? _maxPrice;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet(List<String> origins, double highestPrice) {
    String tempOrigin = _selectedOrigin;
    double tempMaxPrice = _maxPrice ?? highestPrice;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter Products',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            tempOrigin = 'All';
                            tempMaxPrice = highestPrice;
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Origin Country',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: origins.map((origin) {
                      return ChoiceChip(
                        label: Text(origin),
                        selected: tempOrigin == origin,
                        onSelected: (_) {
                          setModalState(() => tempOrigin = origin);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Max Price',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        CurrencyFormatter.formatBdt(tempMaxPrice),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  Slider(
                    value: tempMaxPrice.clamp(0, highestPrice),
                    min: 0,
                    max: highestPrice > 0 ? highestPrice : 5000,
                    divisions: 20,
                    onChanged: (value) {
                      setModalState(() => tempMaxPrice = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          _selectedOrigin = tempOrigin;
                          _maxPrice = tempMaxPrice >= highestPrice
                              ? null
                              : tempMaxPrice;
                        });
                        Navigator.of(context).pop();
                      },
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = 'All';
      _selectedOrigin = 'All';
      _maxPrice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();

    if (productProvider.isLoading && productProvider.products.isEmpty) {
      return const LoadingView(message: 'Loading catalogue...');
    }

    final products = productProvider.products;
    final origins = productProvider.availableOrigins;
    final highestPrice = products.isEmpty
        ? 5000.0
        : products.map((p) => p.price).reduce((a, b) => a > b ? a : b);

    final query = _searchQuery.trim().toLowerCase();
    final filtered = products.where((p) {
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query) ||
          p.originCountry.toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      final matchesOrigin =
          _selectedOrigin == 'All' || p.originCountry == _selectedOrigin;
      final matchesPrice = _maxPrice == null || p.price <= _maxPrice!;
      return matchesQuery && matchesCategory && matchesOrigin && matchesPrice;
    }).toList();

    final hasActiveFilters = _searchQuery.isNotEmpty ||
        _selectedCategory != 'All' ||
        _selectedOrigin != 'All' ||
        _maxPrice != null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search brand, product, or origin...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                icon: const Icon(Icons.tune),
                tooltip: 'Filters',
                onPressed: () => _openFilterSheet(origins, highestPrice),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: AppConstants.productCategories.map((cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CategoryChip(
                  label: cat,
                  isSelected: _selectedCategory == cat,
                  onTap: () => setState(() => _selectedCategory = cat),
                ),
              );
            }).toList(),
          ),
        ),
        if (_selectedOrigin != 'All' || _maxPrice != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
            child: Row(
              children: [
                if (_selectedOrigin != 'All')
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InputChip(
                      label: Text('Origin: $_selectedOrigin'),
                      onDeleted: () => setState(() => _selectedOrigin = 'All'),
                    ),
                  ),
                if (_maxPrice != null)
                  InputChip(
                    label: Text(
                      'Up to ${CurrencyFormatter.formatBdt(_maxPrice!)}',
                    ),
                    onDeleted: () => setState(() => _maxPrice = null),
                  ),
              ],
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyState(
                  icon: Icons.search_off,
                  title: 'No matching products',
                  subtitle: 'Try adjusting your search or filter criteria.',
                  actionLabel: hasActiveFilters ? 'Clear Filters' : null,
                  onAction: hasActiveFilters ? _clearAllFilters : null,
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.60,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final product = filtered[index];
                    return ProductCard(
                      product: product,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
