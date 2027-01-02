import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kissan/features/kyc/shared/screens/universal_kyc_screen.dart';
import 'package:kissan/features/kyc/shared/widgets/kyc_dialog.dart';
import 'package:kissan/features/authentication/presentation/providers/auth_provider.dart';
import 'package:kissan/features/kyc/shared/theme/kyc_theme.dart' show KYCVerificationStatus;
import 'package:kissan/features/add_product/view/add_product_screen.dart';

import 'farmer_kyc_repository.dart';
import '../../models/crop_model.dart';
import '../../models/market_price_model.dart';
import '../../viewmodel/farmer_dashboard_viewmodel.dart';
import '../../viewmodel/farmer_logistics_viewmodel.dart';
import 'package:kissan/features/farmer/screens/farmer_logistics_management_screen.dart';

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key});

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  final FarmerKYCRepository _kycRepo = FarmerKYCRepository();

  @override
  void initState() {
    super.initState();
    _kycRepo.addListener(_onKycChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.appUser != null) {
        _kycRepo.initialize(auth.appUser!.uid);
      }
    });

    if (_kycRepo.status == KYCVerificationStatus.unverified &&
        !_kycRepo.hasShownInitialPopup) {
      _kycRepo.markPopupShown();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showKYCPopup();
      });
    }
  }

  @override
  void dispose() {
    _kycRepo.removeListener(_onKycChanged);
    super.dispose();
  }

  void _onKycChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _showKYCPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return KYCVerificationDialog(
          onLater: () => Navigator.pop(context),
          onClickHere: () {
            Navigator.pop(context);
            _openKYCScreen();
          },
        );
      },
    );
  }

  Future<void> _openKYCScreen() async {
    final result = await Navigator.push<KYCVerificationStatus?>(
      context,
      MaterialPageRoute(builder: (context) => const UniversalKycScreen()),
    );

    if (!mounted) return;

    if (result != null) {
      _kycRepo.updateStatus(result);
      if (result == KYCVerificationStatus.submitted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'KYC verification request submitted. Waiting for admin approval.',
            ),
            backgroundColor: Color(0xFFD97706),
            duration: Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _onFeatureTap(String featureName, bool isRestricted) {
    if (isRestricted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.lock_outline, color: Colors.orange, size: 24),
              const SizedBox(width: 8),
              Text('$featureName Locked'),
            ],
          ),
          content: Text(
            'Access to $featureName is restricted until your KYC verification is completed and approved by an administrator.',
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _openKYCScreen();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F7D3A),
                foregroundColor: Colors.white,
              ),
              child: const Text('Complete KYC'),
            ),
          ],
        ),
      );
    } else {
      if (featureName == 'Sell Produce') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddProductScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening $featureName...'),
            backgroundColor: const Color(0xFF0F7D3A),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userUid = authProvider.appUser?.uid ?? authProvider.firebaseUser?.uid;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final vm = FarmerDashboardViewModel();
            if (userUid != null) {
              vm.initialize(userUid);
            }
            return vm;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final vm = FarmerLogisticsViewModel();
            if (userUid != null) {
              vm.initialize(userUid);
            }
            return vm;
          },
        ),
      ],
      child: Consumer2<FarmerDashboardViewModel, FarmerLogisticsViewModel>(
        builder: (context, vm, logisticsVm, child) {
          if (userUid != null) {
            vm.initialize(userUid);
            logisticsVm.initialize(userUid);
          }

          final status = _kycRepo.status;
          final isUnverified = status == KYCVerificationStatus.unverified;
          final isSubmitted = status == KYCVerificationStatus.submitted;
          final isVerified = status == KYCVerificationStatus.verified;

          final profile = vm.profile;
          final farmerName = (profile?.fullName.isNotEmpty ?? false)
              ? profile!.fullName
              : (authProvider.appUser?.fullName.isNotEmpty ?? false)
                  ? authProvider.appUser!.fullName
                  : 'Farmer';

          final locationText = _buildLocationText(profile, authProvider);
          final profileImgUrl = (profile?.profileImage.isNotEmpty ?? false)
              ? profile!.profileImage
              : authProvider.appUser?.profileImage;

          return Scaffold(
            backgroundColor: const Color(0xFFF8FAF9),
            body: SafeArea(
              child: Column(
                children: [
                  // Testing State Switcher Bar (Frontend Demo Controls)
                  Container(
                    color: Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          const Text(
                            'KYC Mode:',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildStateChip(
                            'Unverified',
                            KYCVerificationStatus.unverified,
                          ),
                          const SizedBox(width: 6),
                          _buildStateChip(
                            'Submitted',
                            KYCVerificationStatus.submitted,
                          ),
                          const SizedBox(width: 6),
                          _buildStateChip('Verified', KYCVerificationStatus.verified),
                        ],
                      ),
                    ),
                  ),

                  // Main Scrollable Dashboard
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // TOP BAR: Kisan Logo, Notification, Profile Avatar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0F7D3A),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.eco,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: const [
                                      Text(
                                        'Kisan',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                      Text(
                                        'Nepal Krishi',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF0F7D3A),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Stack(
                                    children: [
                                      IconButton(
                                        onPressed: () {},
                                        icon: const Icon(
                                          Icons.notifications_outlined,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                      Positioned(
                                        right: 12,
                                        top: 12,
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 4),
                                  // Profile Avatar with Verification Checkmark Badge
                                  Stack(
                                    children: [
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: Colors.grey.shade300,
                                        backgroundImage: (profileImgUrl != null &&
                                                profileImgUrl.isNotEmpty &&
                                                (profileImgUrl.startsWith('http://') ||
                                                    profileImgUrl.startsWith('https://')))
                                            ? NetworkImage(profileImgUrl)
                                            : null,
                                        child: (profileImgUrl == null ||
                                                profileImgUrl.isEmpty ||
                                                (!profileImgUrl.startsWith('http://') &&
                                                    !profileImgUrl.startsWith('https://')))
                                            ? Text(
                                                farmerName.isNotEmpty
                                                    ? farmerName[0].toUpperCase()
                                                    : 'F',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF0F7D3A),
                                                ),
                                              )
                                            : null,
                                      ),
                                      if (isVerified)
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF10B981),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.check,
                                              size: 12,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // KYC Status Notification Banner (Submitted or Unverified prompt)
                          if (isSubmitted) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFCD34D)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.hourglass_top,
                                    color: Color(0xFFB45309),
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text(
                                          'KYC Under Review',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFB45309),
                                            fontSize: 13,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Your KYC verification request has been submitted and is waiting for administrator approval.',
                                          style: TextStyle(
                                            color: Color(0xFF78350F),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ] else if (isUnverified) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFF87171)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: Color(0xFFDC2626),
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text(
                                          'KYC Verification Pending',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFDC2626),
                                            fontSize: 13,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Complete KYC to unlock escrow limits and corporate procurement.',
                                          style: TextStyle(
                                            color: Color(0xFF991B1B),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _openKYCScreen,
                                    style: TextButton.styleFrom(
                                      backgroundColor: const Color(0xFFDC2626),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Verify',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // GREETING & LOCATION
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  'Good morning, $farmerName 👋',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: Color(0xFF0F7D3A),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      locationText,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0F7D3A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // WEATHER CARD
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF5EE),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(
                                    Icons.wb_sunny_rounded,
                                    color: Colors.amber,
                                    size: 32,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: const [
                                          Text(
                                            '26°C',
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Partly Cloudy',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF0F7D3A),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$locationText • Updated now',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF64748B),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        children: const [
                                          Icon(
                                            Icons.water_drop,
                                            size: 12,
                                            color: Colors.blue,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'HUM 68%',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        children: const [
                                          Icon(
                                            Icons.umbrella,
                                            size: 12,
                                            color: Colors.blueAccent,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'RAIN 20%',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // QUICK ACTIONS HEADER
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'QUICK ACTIONS',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const Text(
                                'Instant Access',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F7D3A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // QUICK ACTIONS GRID (2x2)
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.6,
                            children: [
                              _buildQuickActionCard(
                                icon: Icons.qr_code_scanner,
                                iconBg: const Color(0xFFE8F5E9),
                                iconColor: const Color(0xFF0F7D3A),
                                title: 'Scan Crop',
                                subtitle: 'AI Health Check',
                                isRestricted: false,
                                onTap: () => _onFeatureTap('Scan Crop', false),
                              ),
                              _buildQuickActionCard(
                                icon: Icons.support_agent,
                                iconBg: const Color(0xFFFFFBEB),
                                iconColor: const Color(0xFFB45309),
                                title: 'Ask Expert',
                                subtitle: 'Advisory Support',
                                isRestricted: false,
                                onTap: () => _onFeatureTap('Ask Expert', false),
                              ),
                              _buildQuickActionCard(
                                icon: Icons.local_shipping_outlined,
                                iconBg: const Color(0xFFEFF6FF),
                                iconColor: const Color(0xFF2563EB),
                                title: 'Sell Produce',
                                subtitle: isVerified
                                    ? 'Direct Listing'
                                    : 'Locked (KYC Required)',
                                isRestricted: !isVerified,
                                onTap: () =>
                                    _onFeatureTap('Sell Produce', !isVerified),
                              ),
                              _buildQuickActionCard(
                                icon: Icons.handshake_outlined,
                                iconBg: const Color(0xFFF3E8FF),
                                iconColor: const Color(0xFF7C3AED),
                                title: 'Find Buyers',
                                subtitle: isVerified
                                    ? 'Verified Leads'
                                    : 'Locked (KYC Required)',
                                isRestricted: !isVerified,
                                onTap: () =>
                                    _onFeatureTap('Find Buyers', !isVerified),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // LOGISTICS REQUESTS WIDGET
                          _buildLogisticsWidget(context, logisticsVm),
                          const SizedBox(height: 20),

                          // MY CROPS HEADER
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'MY CROPS',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1E293B),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2E8F0),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${vm.crops.length} Active',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Text(
                                'View all >',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F7D3A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // MY CROPS SECTION (Loading, Error, Empty, or Data State)
                          _buildCropsSection(vm),
                          const SizedBox(height: 20),

                          // MARKET PRICES HEADER
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'MARKET PRICES',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const Text(
                                'View all >',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F7D3A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Kalimati & Chitwan Mandi daily wholesale',
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                          const SizedBox(height: 10),

                          // MARKET PRICES LIST (Loading, Error, Empty, or Data State)
                          _buildMarketPricesSection(vm),
                          const SizedBox(height: 20),

                          // AGRI ADVISORY TIP
                          _buildAdvisorySection(vm),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _buildLocationText(dynamic profile, AuthProvider authProvider) {
    if (profile != null) {
      final district = profile.district.toString().trim();
      final province = profile.province.toString().trim();
      if (district.isNotEmpty && province.isNotEmpty) {
        return '$district, $province';
      } else if (district.isNotEmpty) {
        return district;
      } else if (profile.address.toString().trim().isNotEmpty) {
        return profile.address.toString().trim();
      }
    }
    return 'Chitwan, Nepal';
  }

  Widget _buildCropsSection(FarmerDashboardViewModel vm) {
    if (vm.isCropsLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF0F7D3A),
            ),
          ),
        ),
      );
    }

    if (vm.cropsError != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF87171)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFDC2626)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                vm.cropsError!,
                style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, color: Color(0xFFDC2626)),
              onPressed: () => vm.refreshData(),
            ),
          ],
        ),
      );
    }

    if (vm.crops.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: const [
            Icon(Icons.grass_outlined, size: 36, color: Color(0xFF94A3B8)),
            SizedBox(height: 8),
            Text(
              'No active crops added yet',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF475569),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Add your crop records in Firestore to track health & harvest stages.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      );
    }

    // Render list of crops (up to 2 in side-by-side view)
    return Row(
      children: [
        Expanded(
          child: _buildCropCard(vm.crops[0]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: vm.crops.length > 1
              ? _buildCropCard(vm.crops[1])
              : Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Center(
                    child: Text(
                      '+ Add More Crops',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F7D3A),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildCropCard(CropModel crop) {
    final isHealthy = crop.healthStatus.toLowerCase().contains('healthy');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 40,
                  height: 40,
                  color: isHealthy ? Colors.green.shade100 : Colors.amber.shade100,
                  child: Icon(
                    isHealthy ? Icons.grass : Icons.eco,
                    color: isHealthy ? const Color(0xFF0F7D3A) : Colors.amber.shade800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      crop.displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isHealthy
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${crop.healthStatus} (${crop.healthPercentage}%)',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: isHealthy
                              ? const Color(0xFF2E7D32)
                              : const Color(0xFFB45309),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Stage\n${crop.stage}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                'Est. Harvest\n${crop.estimatedHarvest}',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                  height: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMarketPricesSection(FarmerDashboardViewModel vm) {
    if (vm.isMarketPricesLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF0F7D3A),
            ),
          ),
        ),
      );
    }

    if (vm.marketPricesError != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF87171)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFDC2626)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                vm.marketPricesError!,
                style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, color: Color(0xFFDC2626)),
              onPressed: () => vm.refreshData(),
            ),
          ],
        ),
      );
    }

    if (vm.marketPrices.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: const [
            Icon(Icons.trending_up, size: 36, color: Color(0xFF94A3B8)),
            SizedBox(height: 8),
            Text(
              'No market prices available',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF475569),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Daily wholesale market prices from local mandis will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: vm.marketPrices.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final isLast = idx == vm.marketPrices.length - 1;
          final iconColor = item.isPositive
              ? (idx % 2 == 0 ? Colors.amber.shade700 : Colors.orange)
              : Colors.red;

          return Column(
            children: [
              _buildMarketPriceItem(
                iconColor: iconColor,
                title: item.commodityName,
                subtitle: item.mandiName,
                price: 'NPR ${item.price}',
                change: item.priceChange,
                isPositive: item.isPositive,
              ),
              if (!isLast)
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAdvisorySection(FarmerDashboardViewModel vm) {
    final advisory = vm.advisory;
    final title = advisory?.title ?? 'AGRI ADVISORY TIP';
    final dateLabel = advisory?.dateLabel ?? 'Today';
    final content = (advisory?.content.isNotEmpty ?? false)
        ? advisory!.content
        : 'Timely weed management in tillering stage improves grain yield by up to 25%. Ensure adequate water level.';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.lightbulb,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB45309),
                      ),
                    ),
                    Text(
                      dateLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF78350F),
                      ),
                    ),
                  ],
                ),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF78350F),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogisticsWidget(BuildContext context, FarmerLogisticsViewModel logisticsVm) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: logisticsVm,
              child: const FarmerLogisticsManagementScreen(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_shipping,
                    color: Color(0xFF0F7D3A),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Logistics Requests',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Arrange transportation for your agricultural products.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF64748B)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLogisticsMetricChip(
                  '${logisticsVm.activeRequestsCount}',
                  'Active Requests',
                  const Color(0xFF0F7D3A),
                ),
                _buildLogisticsMetricChip(
                  '${logisticsVm.receivedOffersCount}',
                  'Offers Received',
                  Colors.orange,
                ),
                _buildLogisticsMetricChip(
                  '${logisticsVm.pendingNegotiationsCount}',
                  'Negotiations',
                  Colors.purple,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogisticsMetricChip(String count, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildStateChip(String label, KYCVerificationStatus targetStatus) {
    final isSelected = _kycRepo.status == targetStatus;
    return GestureDetector(
      onTap: () {
        _kycRepo.updateStatus(targetStatus);
        if (targetStatus == KYCVerificationStatus.verified) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'KYC filled successfully. Your account is now verified!',
              ),
              backgroundColor: Color(0xFF10B981),
              duration: Duration(seconds: 4),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F7D3A) : Colors.white12,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isRestricted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRestricted
                ? Colors.orange.withValues(alpha: 0.5)
                : const Color(0xFFE2E8F0),
            width: isRestricted ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                if (isRestricted)
                  const Icon(Icons.lock, size: 14, color: Colors.orange),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: isRestricted
                    ? Colors.orange.shade800
                    : const Color(0xFF64748B),
                fontWeight: isRestricted ? FontWeight.bold : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketPriceItem({
    required Color iconColor,
    required String title,
    required String subtitle,
    required String price,
    required String change,
    required bool isPositive,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.eco, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$price /kg',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isPositive
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  change,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isPositive
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
