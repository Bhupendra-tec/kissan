import 'package:flutter/material.dart';

import '../../../shared/widgets/app_bottom_nav_bar.dart';
import '../../add_product/view/add_product_screen.dart';
import '../../buyer/screen/make_dashboard/buyer_dashboard.dart';
import '../../farmer/screen/make_dashboard/farmer_dashboard.dart';
import '../../kyc/expert/screens/permanent_expert_dashboard.dart' show ExpertDashboardPage;
import '../../experts/screens/vet_profile.dart' show VetProfilePage;
import '../../logistics/screens/driver_profile.dart' show DriverProfilePage;
import '../../logistics/screens/permanent_logistics_dashboard.dart' show TransporterDashboardPage;
import '../../profile/buyer_profile.dart';
import '../../profile/farmer/screen/farmer_profile.dart';
import '../../profile/wholesaler_profile.dart';
import '../../wholesaler_dashboard/screens/wholesaler_dashboard_screen.dart';
import '../../market/screens/marketplace_screen.dart';
import '../../community/screens/community_feed_screen.dart';
import '../../community/services/community_post_repository.dart';
import '../../buyer/screen/make_dashboard/buyer_kyc_repository.dart'
    as buyer_kyc;
import '../../farmer/screen/make_dashboard/farmer_kyc_repository.dart'
    as farmer_kyc;
import '../../kyc/shared/theme/kyc_theme.dart' show KYCVerificationStatus;
import '../../kyc/expert/expert_kyc_repository.dart';
import '../../kyc/wholesaler/wholesaler_kyc_repository.dart';
import '../../logistics/models/logistics_session.dart' as logistics_session;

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
  final String? userName;

  const MainNavigationScreen({super.key, this.userRole, this.userName});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  static const int _profileIndex = 4;

  int selectedIndex = 0;

  /// The community feed store: one shared, database-backed feed for
  /// every role, so a post made by any actor (vet, farmer, buyer, ...)
  /// appears in every other actor's Community tab and survives
  /// logout/login.
  final CommunityPostRepository _communityPostRepository =
      CommunityPostRepository.shared();

  /// True when this role has its own full profile screen.
  bool get _hasCustomProfile =>
      widget.userRole == UserRole.vet ||
      widget.userRole == UserRole.logisticProvider ||
      widget.userRole == UserRole.wholesaler ||
      widget.userRole == UserRole.buyer ||
      widget.userRole == UserRole.farmer;

  /// Whether the current role's KYC has been verified, from that role's
  /// KYC store. Every role's dashboard/form syncs its displayed status
  /// into its store, so a verified user is recognized here; a missing
  /// role defaults to unverified, so posting stays blocked.
  bool get _isKycVerified {
    switch (widget.userRole) {
      case UserRole.farmer:
        return farmer_kyc.FarmerKYCRepository().status ==
            farmer_kyc.KYCVerificationStatus.verified;
      case UserRole.buyer:
        return buyer_kyc.BuyerKYCRepository().status ==
            buyer_kyc.KYCVerificationStatus.verified;
      case UserRole.vet:
        return ExpertKYCRepository().status ==
            KYCVerificationStatus.verified;
      case UserRole.wholesaler:
        return WholesalerKYCRepository().status ==
            KYCVerificationStatus.verified;
      case UserRole.logisticProvider:
        return logistics_session.LogisticsSession.instance.kycStatus ==
            KYCVerificationStatus.verified;
      case null:
        return false;
    }
  }

  Widget _buildProfilePage() {
    switch (widget.userRole) {
      case UserRole.vet:
        return VetProfilePage(name: widget.userName ?? '');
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

    // Role-specific home dashboards (index 0).
    if (selectedIndex == 0) {
      if (widget.userRole == UserRole.farmer) {
        return const FarmerDashboard();
      } else if (widget.userRole == UserRole.buyer) {
        return const BuyerDashboard();
      } else if (widget.userRole == UserRole.wholesaler) {
        return const WholesalerDashboardScreen();
      } else if (widget.userRole == UserRole.vet) {
        return ExpertDashboardPage(name: widget.userName ?? 'Dr. Sameer Wagle');
      } else if (widget.userRole == UserRole.logisticProvider) {
        return const TransporterDashboardPage();
      }
    }

    // The Market tab shows the full Kisan Marketplace for every role.
    if (selectedIndex == 1) {
      return const MarketplaceScreen();
    }

    // The Community tab shows the shared community feed for every role.
    if (selectedIndex == 3) {
      return SafeArea(
        child: CommunityFeedScreen(
          userName: widget.userName,
          userRoleLabel: widget.userRole?.label,
          isKycVerified: _isKycVerified,
          postRepository: _communityPostRepository,
        ),
      );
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

    // Home (index 0) and the centre '+' button (index 2) use simple placeholder pages.
    return SafeArea(child: selectedIndex == 0 ? pages[0] : pages[1]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: selectedIndex,
        onDestinationSelected: (index) {
          if (index == 2) {
            // Role Gate: Verify Farmer permission before launching AddProductScreen
            final isFarmer = widget.userRole == UserRole.farmer || widget.userRole == null;
            if (isFarmer) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddProductScreen()),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Access Restricted: Only verified Farmers can post products to the Marketplace.'),
                  backgroundColor: Colors.redAccent,
                  duration: Duration(seconds: 3),
                ),
              );
            }
          } else {
            setState(() {
              selectedIndex = index;
            });
          }
        },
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
