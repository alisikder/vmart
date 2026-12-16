import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../utils/app_constants.dart';
import 'cart_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'wishlist_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  Future<void> _onDestinationSelected(int index) async {
    if (index == 3) {
      final auth = context.read<AuthProvider>();
      if (!auth.isLoggedIn) {
        final loggedIn = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => const LoginScreen(
              reasonMessage:
                  'Sign in with a demo account to view your profile, saved addresses, and orders.',
            ),
          ),
        );
        if (loggedIn != true || !mounted) {
          return;
        }
      }
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartCount = context.select<CartProvider, int>(
      (c) => c.totalItemCount,
    );

    final pages = [
      HomeScreen(onViewBag: () => _onDestinationSelected(2)),
      const ExploreScreen(),
      CartScreen(onBrowsePressed: () => _onDestinationSelected(0)),
      ProfileScreen(onLoggedOut: () => _onDestinationSelected(0)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              AppConstants.appName,
              style: VMartTheme.displayStyle(context, fontSize: 24),
            ),
            const SizedBox(width: 8),
            Text(
              'Imported Atelier',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Material(
              color: theme.colorScheme.surfaceContainerLowest,
              shape: const CircleBorder(),
              child: IconButton(
                icon: const Icon(Icons.favorite_outline, size: 20),
                tooltip: 'Saved wishlist',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const WishlistScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Shop',
          ),
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              backgroundColor: theme.colorScheme.primary,
              textColor: theme.colorScheme.onPrimary,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              backgroundColor: theme.colorScheme.primary,
              textColor: theme.colorScheme.onPrimary,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
