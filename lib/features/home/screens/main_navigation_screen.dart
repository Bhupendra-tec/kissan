
import 'package:flutter/material.dart';

// Path: lib/features/home/screens/main_navigation_screen.dart
import '../../kyc/buyer/screens/buyer_kyc_dashboard.dart';
import '../../kyc/farmer/screens/farmer_kyc_dashboard.dart';
import '../../kyc/expert/screens/temporary_expert_dashboard.dart';
import '../../experts/screens/vet_profile.dart' show VetProfilePage;
import '../../logistics/screens/driver_profile.dart' show DriverProfilePage;
import '../../logistics/screens/logistics_dashboard.dart' show LogisticsDashboard;
import '../../profile/buyer_profile.dart';
import '../../profile/farmer_profile.dart';
import '../../profile/wholesaler_profile.dart';
import '../../kyc/wholesaler/screens/temporary_wholesaler_dashboard.dart';
import '../../market/screens/marketplace_screen.dart';

/// Roles a user can pick on the signup screen.
enum UserRole { farmer, buyer, wholesaler, vet, logisticProvider }

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.farmer:
        return 'Farmer';
      case UserRole.buyer:
        return 'Buyer';
      case UserRole.wholesaler:
        return 'Wholesaler';
      case UserRole.vet:
        return 'Vet or Agriculture Expert';
      case UserRole.logisticProvider:
        return 'Logistic Provider';
    }
  }
}

class MainNavigationScreen extends StatefulWidget {
  /// Optional, so existing calls like `const MainNavigationScreen()`
  /// (e.g. from the Google sign-in screen) still compile.
  final UserRole? userRole;

  const MainNavigationScreen({super.key, this.userRole});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  static const int _profileIndex = 4;

  int selectedIndex = 0;

  /// True when this role has its own full profile screen.
  bool get _hasCustomProfile =>
      widget.userRole == UserRole.vet ||
      widget.userRole == UserRole.logisticProvider ||
      widget.userRole == UserRole.wholesaler ||
      widget.userRole == UserRole.buyer ||
      widget.userRole == UserRole.farmer;

  Widget _buildProfilePage() {
    switch (widget.userRole) {
      case UserRole.vet:
        return const VetProfilePage();
      case UserRole.logisticProvider:
        return const DriverProfilePage();
      case UserRole.wholesaler:
        return const WholesalerProfilePage();
      case UserRole.buyer:
        return const BuyerProfilePage();
      case UserRole.farmer:
        return const FarmerProfilePage();
      default:
        return const FarmerProfilePage();
    }
  }

  Widget _buildBody() {
    // Vet and driver profiles have their own header and SafeArea,
    // so they are shown without the outer SafeArea.
    if (selectedIndex == _profileIndex) {
      final profile = _buildProfilePage();
      return _hasCustomProfile ? profile : SafeArea(child: profile);
    }

    // Farmers get their dedicated KYC dashboard.
    if (selectedIndex == 0 && widget.userRole == UserRole.farmer) {
      return const FarmerKYCDashboard();
    }

    // Buyers get their dedicated KYC dashboard.
    if (selectedIndex == 0 && widget.userRole == UserRole.buyer) {
      return const BuyerKYCDashboard();
    }

    if (selectedIndex == 0 && widget.userRole == UserRole.vet) {
      return const TemporaryExpertDashboard();
    }

    // Wholesalers get a dedicated dashboard on the Home tab.
    if (selectedIndex == 0 && widget.userRole == UserRole.wholesaler) {
      return const TemporaryWholesalerDashboard();
    }

    // Logistics providers get a dedicated dashboard on the Home tab.
    if (widget.userRole == UserRole.logisticProvider && selectedIndex == 0) {
      return const LogisticsDashboard();
    }

    const pages = <Widget>[
      _SimplePage(
        title: 'Home',
        icon: Icons.home_outlined,
        description: 'Welcome to Kissan',
      ),
      _SimplePage(
        title: 'Community',
        icon: Icons.people_outline,
        description: 'Connect with the Kissan community',
      ),
    ];

    // The Market tab shows the full Kisan Marketplace for every role.
    if (selectedIndex == 1) {
      return const MarketplaceScreen();
    }

    // Home (index 0) and Community (index 3) use simple placeholder pages.
    return SafeArea(child: selectedIndex == 0 ? pages[0] : pages[1]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: _MarketBottomNav(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}

/// Bottom navigation bar with a central raised green "+" button.
///
/// Arrangement (matches the reference screenshot):
///   Home · Market · [ + ] · Community · Profile
class _MarketBottomNav extends StatelessWidget {
  const _MarketBottomNav({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _green = Color(0xFF15963F);
  static const _muted = Color(0xFF7A8A80);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE6ECE8))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Home',
                selected: selectedIndex == 0,
                onTap: () => onDestinationSelected(0),
              ),
              _NavItem(
                icon: Icons.storefront_outlined,
                selectedIcon: Icons.storefront_rounded,
                label: 'Market',
                selected: selectedIndex == 1,
                onTap: () => onDestinationSelected(1),
              ),
              // Central green "+" button
              _CenterAddButton(onTap: () => onDestinationSelected(2)),
              _NavItem(
                icon: Icons.people_outline_rounded,
                selectedIcon: Icons.people_rounded,
                label: 'Community',
                selected: selectedIndex == 3,
                onTap: () => onDestinationSelected(3),
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: 'Profile',
                selected: selectedIndex == 4,
                onTap: () => onDestinationSelected(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? _MarketBottomNav._green : _MarketBottomNav._muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? selectedIcon : icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  const _CenterAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Transform.translate(
          offset: const Offset(0, -14),
          child: Material(
            color: _MarketBottomNav._green,
            shape: const CircleBorder(),
            elevation: 6,
            shadowColor: _MarketBottomNav._green.withValues(alpha: 0.5),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: const SizedBox(
                width: 56,
                height: 56,
                child: Icon(Icons.add_rounded, color: Colors.white, size: 32),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SimplePage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const _SimplePage({
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 75,
            color: const Color(0xFF15963F),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
