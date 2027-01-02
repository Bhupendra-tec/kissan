import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/state/profile_avatar_store.dart';
import '../../kyc/shared/theme/kyc_theme.dart';
import '../../kyc/shared/widgets/kyc_alert_banner.dart';
import '../../kyc/shared/widgets/kyc_dialog.dart';
import '../models/logistics_session.dart';
import '../../kyc/shared/screens/universal_kyc_screen.dart';
import '../../authentication/presentation/providers/auth_provider.dart';
import '../models/delivery_request_model.dart';
import '../models/logistics_settlement_model.dart';
import '../viewmodel/logistics_dashboard_viewmodel.dart';
import '../viewmodel/logistics_marketplace_viewmodel.dart';
import 'logistics_request_management_screen.dart';
import 'logistics_request_details_screen.dart';

class _C {
  static const bg = Color(0xFFF8FAF9);
  static const card = Colors.white;
  static const border = Color(0xFFE2E8F0);
  static const text = Color(0xFF1E293B);
  static const muted = Color(0xFF64748B);

  static const green = Color(0xFF0F7D3A);
  static const greenDark = Color(0xFF0F7D3A);
  static const greenLight = Color(0xFFE8F5E9);

  static const red = Color(0xFFD32F2F);
  static const orange = Color(0xFFE8890C);
  static const blue = Color(0xFF1565C0);
}

class TransporterDashboardPage extends StatelessWidget {
  const TransporterDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LogisticsDashboardViewModel()),
        ChangeNotifierProvider(create: (_) => LogisticsMarketplaceViewModel()),
      ],
      child: const _TransporterDashboardView(),
    );
  }
}

class _TransporterDashboardView extends StatefulWidget {
  const _TransporterDashboardView();

  @override
  State<_TransporterDashboardView> createState() =>
      _TransporterDashboardViewState();
}

class _TransporterDashboardViewState extends State<_TransporterDashboardView> {
  bool _online = true;
  late KYCVerificationStatus _status;
  bool _prompted = false;

  String get _displayName {
    final raw = LogisticsSession.instance.user?.name.trim() ?? '';
    final name = raw.isEmpty ? 'Logistics Partner' : raw;
    return name[0].toUpperCase() + name.substring(1);
  }

  @override
  void initState() {
    super.initState();
    _status = LogisticsSession.instance.kycStatus;
    LogisticsSession.instance.addListener(_onChange);
    ProfileAvatarStore.instance.addListener(_onChange);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePromptKyc());
  }

  @override
  void dispose() {
    LogisticsSession.instance.removeListener(_onChange);
    ProfileAvatarStore.instance.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) {
      setState(() {
        _status = LogisticsSession.instance.kycStatus;
      });
    }
  }

  void _maybePromptKyc() {
    if (_prompted) return;
    _prompted = true;
    final session = LogisticsSession.instance;
    if (session.isLoggedIn &&
        session.kycStatus == KYCVerificationStatus.unverified) {
      _showKycPromptDialog();
    }
  }

  void _showKycPromptDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return KYCVerificationDialog(
          onLater: () => Navigator.pop(context),
          onClickHere: () {
            Navigator.pop(context);
            _openKyc();
          },
        );
      },
    );
  }

  Future<void> _openKyc() async {
    final result = await Navigator.push<KYCVerificationStatus?>(
      context,
      MaterialPageRoute(builder: (_) => const UniversalKycScreen()),
    );
    if (result != null && mounted) {
      setState(() {
        _status = result;
      });
      LogisticsSession.instance.setKycStatus(result);
    }
  }

  void _onStatusTap(KYCVerificationStatus targetStatus) {
    setState(() {
      _status = targetStatus;
    });
    LogisticsSession.instance.setKycStatus(targetStatus);

    if (targetStatus == KYCVerificationStatus.verified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Logistics KYC verified successfully! All features unlocked.',
          ),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }

  void _showRestrictedActionDialog() {
    final isSubmitted = _status == KYCVerificationStatus.submitted;
    final message = isSubmitted
        ? 'Your KYC verification is currently under review. This feature will become available after approval.'
        : 'Complete your KYC verification to access this feature.';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.lock_outline, color: Colors.orange, size: 24),
            const SizedBox(width: 8),
            const Text('Feature Locked'),
          ],
        ),
        content: Text(
          message,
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
              _openKyc();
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
  }

  void _onFeatureTap(String featureName, bool isRestricted) {
    if (isRestricted) {
      _showRestrictedActionDialog();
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

  Widget _buildStatusBar() {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Text(
            'Logistics KYC Mode:',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          _buildStateChip('Unverified', KYCVerificationStatus.unverified),
          const SizedBox(width: 6),
          _buildStateChip('Submitted', KYCVerificationStatus.submitted),
          const SizedBox(width: 6),
          _buildStateChip('Verified', KYCVerificationStatus.verified),
        ],
      ),
    );
  }

  Widget _buildStateChip(String label, KYCVerificationStatus targetStatus) {
    final isSelected = _status == targetStatus;
    return GestureDetector(
      onTap: () => _onStatusTap(targetStatus),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? _C.green : Colors.white12,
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

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userUid = authProvider.appUser?.uid ?? authProvider.firebaseUser?.uid;
    final vm = Provider.of<LogisticsDashboardViewModel>(context);
    final marketplaceVm = Provider.of<LogisticsMarketplaceViewModel>(context);

    if (userUid != null && userUid.isNotEmpty) {
      vm.initialize(userUid);
      marketplaceVm.initialize(userUid);
    }

    final isVerified = _status == KYCVerificationStatus.verified;
    final profileName = (vm.profile?.fullName.isNotEmpty ?? false)
        ? vm.profile!.fullName
        : _displayName;

    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TOP BAR: Kisan Logo, Notification, Profile Avatar
                    _TopBar(isVerified: isVerified),
                    const SizedBox(height: 16),

                    // KYC Status Alert Banner
                    KYCStatusAlertBanner(
                      status: _status,
                      onClickHere: _openKyc,
                    ),
                    const SizedBox(height: 16),

                    // GREETING & ONLINE PILL
                    _Greeting(name: profileName),
                    const SizedBox(height: 16),

                    _ProfileCard(
                      name: profileName,
                      online: _online && isVerified,
                      vehicleType: vm.profile?.vehicleType,
                      plateNumber: vm.profile?.plateNumber,
                      temperatureControl: vm.profile?.temperatureControl,
                      baseCentre: vm.profile?.baseCentre,
                      deliveriesCount: vm.profile?.deliveriesCount.toInt(),
                      onToggle: (v) {
                        if (!isVerified) {
                          _showRestrictedActionDialog();
                        } else {
                          setState(() => _online = v);
                        }
                      },
                      isVerified: isVerified,
                    ),
                    const SizedBox(height: 16),

                    // WEATHER CARD
                    const _WeatherCard(),
                    const SizedBox(height: 20),

                    // QUICK ACTIONS HEADER
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'QUICK ACTIONS',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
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
                          icon: Icons.local_gas_station,
                          iconBg: const Color(0xFFE8F5E9),
                          iconColor: const Color(0xFF0F7D3A),
                          title: 'Fuel Log',
                          subtitle: 'Rebate Stations',
                          isRestricted: false,
                          onTap: () => _onFeatureTap('Fuel Log', false),
                        ),
                        _buildQuickActionCard(
                          icon: Icons.local_police,
                          iconBg: const Color(0xFFFFFBEB),
                          iconColor: const Color(0xFFB45309),
                          title: 'NVC Helpline',
                          subtitle: 'Highway Support',
                          isRestricted: false,
                          onTap: () => _onFeatureTap('NVC Helpline', false),
                        ),
                        _buildQuickActionCard(
                          icon: Icons.receipt_long,
                          iconBg: const Color(0xFFEFF6FF),
                          iconColor: const Color(0xFF2563EB),
                          title: 'Toll Pass',
                          subtitle: 'Fastag e-Wallet',
                          isRestricted: false,
                          onTap: () => _onFeatureTap('Toll Pass', false),
                        ),
                        _buildQuickActionCard(
                          icon: Icons.local_shipping_outlined,
                          iconBg: const Color(0xFFF3E8FF),
                          iconColor: const Color(0xFF7C3AED),
                          title: 'Freight Bids',
                          subtitle: 'See All (${vm.availableLoadsCount})',
                          isRestricted: !isVerified,
                          onTap: () =>
                              _onFeatureTap('Freight Bids', !isVerified),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _StatsGrid(vm: vm),
                    const SizedBox(height: 20),
                    _buildIncomingRequestsWidget(context, marketplaceVm),
                    const SizedBox(height: 20),
                    _buildActiveMissionSection(vm),
                    const SizedBox(height: 20),
                    _SectionHeader(
                      title: 'Available Freight Bids',
                      subtitle: 'Onboard & Ready Freight Queue',
                      trailing: GestureDetector(
                        onTap: () {
                          if (!isVerified) {
                            _showRestrictedActionDialog();
                          }
                        },
                        child: Text(
                          'See All (${vm.availableLoadsCount}) →',
                          style: const TextStyle(
                            color: _C.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildFreightBidsSection(context, vm, isVerified, profileName),
                    const SizedBox(height: 20),
                    const _SectionHeader(
                      title: 'Recent Settlements',
                      trailing: Text(
                        'Direct Bank Auto-Transfer',
                        style: TextStyle(color: _C.muted, fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildSettlementsSection(vm),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveMissionSection(LogisticsDashboardViewModel vm) {
    final mission = vm.activeMission;
    if (mission == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _C.greenDark,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.navigation, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'ACTIVE MISSION • LIVE ROUTE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'STANDBY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'No active trip in transit',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Accept available freight bids to start a new mission.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.greenDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.navigation, color: Colors.white, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'ACTIVE MISSION • LIVE ROUTE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'TRIP #${mission.id.substring(0, mission.id.length > 8 ? 8 : mission.id.length).toUpperCase()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${mission.pickupLocation} → ${mission.destinationLocation}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.amber, size: 14),
              const SizedBox(width: 4),
              Text(
                'Cargo: ${mission.title}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: 0.65,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'In-Transit • En Route',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                '65% Completed',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFreightBidsSection(
    BuildContext context,
    LogisticsDashboardViewModel vm,
    bool isVerified,
    String profileName,
  ) {
    if (vm.isBidsLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.border),
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _C.green,
            ),
          ),
        ),
      );
    }

    if (vm.errorMessage != null) {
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
                vm.errorMessage!,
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

    if (vm.availableBids.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.border),
        ),
        child: Column(
          children: const [
            Icon(Icons.local_shipping_outlined, size: 36, color: Color(0xFF94A3B8)),
            SizedBox(height: 8),
            Text(
              'No available freight bids',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF475569),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'New freight requests from farmers and wholesalers will appear here in real-time.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: vm.availableBids.map((bid) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10.0),
          child: _BidCard(
            title: bid.title,
            meta: bid.meta,
            tag: bid.tag,
            from: bid.pickupLocation,
            to: bid.destinationLocation,
            distance: bid.distanceText ?? 'Distance: ${bid.distanceKm.toStringAsFixed(0)} km',
            price: 'NPR ${bid.offerPrice.toStringAsFixed(0)}',
            priceLabel: bid.priceLabel,
            primaryLabel: 'Accept Bid',
            secondaryLabel: 'Counter Rate',
            onAccept: () async {
              if (!isVerified) {
                _showRestrictedActionDialog();
              } else {
                final marketplaceVm = Provider.of<LogisticsMarketplaceViewModel>(context, listen: false);
                final success = await marketplaceVm.directAcceptRequest(
                  requestId: bid.id,
                  transporterName: profileName,
                  agreedPrice: bid.offerPrice,
                );

                if (context.mounted) {
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Bid for "${bid.title}" accepted! Assigned to mission.'),
                        backgroundColor: const Color(0xFF10B981),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(marketplaceVm.errorMessage ?? 'Failed to accept bid.'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                }
              }
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSettlementsSection(LogisticsDashboardViewModel vm) {
    if (vm.settlements.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.border),
        ),
        child: Column(
          children: const [
            Icon(Icons.account_balance_wallet_outlined, size: 36, color: Color(0xFF94A3B8)),
            SizedBox(height: 8),
            Text(
              'No recent settlements yet',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF475569),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Completed trip payments and direct bank transfers will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: vm.settlements.map((s) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: _SettlementTile(
            title: s.tripTitle,
            subtitle: s.subtitle,
            amount: s.amountLabel,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIncomingRequestsWidget(
    BuildContext context,
    LogisticsMarketplaceViewModel marketplaceVm,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: marketplaceVm,
              child: const LogisticsRequestManagementScreen(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.border),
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
                    color: _C.greenLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.mark_unread_chat_alt,
                    color: _C.green,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Incoming Requests',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _C.text,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Explore transportation requests from nearby Farmers.',
                        style: TextStyle(fontSize: 11, color: _C.muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: _C.muted),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricChip(
                  '${marketplaceVm.availableRequestsCount}',
                  'Available',
                  _C.green,
                ),
                _buildMetricChip(
                  '${marketplaceVm.submittedOffersCount}',
                  'My Offers',
                  Colors.blue,
                ),
                _buildMetricChip(
                  '${marketplaceVm.activeNegotiationsCount}',
                  'Negotiations',
                  Colors.purple,
                ),
                _buildMetricChip(
                  '${marketplaceVm.confirmedDeliveriesCount}',
                  'Confirmed',
                  Colors.amber.shade800,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricChip(String count, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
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
}

// Top Bar
class _TopBar extends StatelessWidget {
  final bool isVerified;
  const _TopBar({required this.isVerified});

  @override
  Widget build(BuildContext context) {
    final avatarPath = ProfileAvatarStore.instance.avatarPath;
    final hasAvatar =
        avatarPath != null &&
        avatarPath.isNotEmpty &&
        File(avatarPath).existsSync();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _C.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.eco, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kisan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _C.text,
                  ),
                ),
                Text(
                  'Nepal Krishi',
                  style: TextStyle(
                    fontSize: 12,
                    color: _C.green,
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
                    color: _C.text,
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
            Stack(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: hasAvatar
                      ? FileImage(File(avatarPath))
                      : null,
                  child: hasAvatar
                      ? null
                      : const Icon(
                          Icons.local_shipping,
                          color: _C.green,
                          size: 22,
                        ),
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
    );
  }
}

// Greeting
class _Greeting extends StatelessWidget {
  final String name;
  const _Greeting({required this.name});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Namaste, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _C.text,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'NVC Active',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: _C.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const _Pill(text: 'ONLINE', color: _C.green, icon: Icons.circle),
      ],
    );
  }
}

// Weather card
class _WeatherCard extends StatelessWidget {
  const _WeatherCard();

  @override
  Widget build(BuildContext context) {
    return Container(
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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '24°C',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _C.text,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Partly Cloudy',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _C.green,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2),
                Text(
                  'Kathmandu • Updated now',
                  style: TextStyle(fontSize: 11, color: _C.muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.water_drop, size: 12, color: Colors.blue),
                    SizedBox(width: 4),
                    Text(
                      'HUM 62%',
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.umbrella, size: 12, color: Colors.blueAccent),
                    SizedBox(width: 4),
                    Text(
                      'RAIN 10%',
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
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final bool online;
  final ValueChanged<bool> onToggle;
  final String name;
  final String? vehicleType;
  final String? plateNumber;
  final String? temperatureControl;
  final String? baseCentre;
  final int? deliveriesCount;
  final bool isVerified;

  const _ProfileCard({
    required this.online,
    required this.onToggle,
    required this.name,
    this.vehicleType,
    this.plateNumber,
    this.temperatureControl,
    this.baseCentre,
    this.deliveriesCount,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context) {
    final avatarPath = ProfileAvatarStore.instance.avatarPath;
    final hasAvatar =
        avatarPath != null &&
        avatarPath.isNotEmpty &&
        File(avatarPath).existsSync();

    final hasVehicle = vehicleType != null && vehicleType!.isNotEmpty;
    final vehicleNameText = hasVehicle
        ? '$vehicleType ${plateNumber != null && plateNumber!.isNotEmpty ? "• $plateNumber" : ""}'
        : 'Vehicle Information Pending';

    final vehicleSubText = (temperatureControl != null && temperatureControl!.isNotEmpty)
        ? temperatureControl!
        : (baseCentre != null && baseCentre!.isNotEmpty)
            ? 'Base: $baseCentre'
            : 'Standard Freight Transport';

    final pillText = hasVehicle ? vehicleType! : 'Carrier Ready';

    final hasTrips = deliveriesCount != null && deliveriesCount! > 0;
    final ratingText = hasTrips ? '4.8' : '0.0';
    final tripsText = hasTrips ? '$deliveriesCount Trips Done' : '0 Trips Done';

    return _Card(
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: _C.greenLight,
                backgroundImage: hasAvatar ? FileImage(File(avatarPath)) : null,
                child: hasAvatar
                    ? null
                    : const Icon(Icons.person, color: _C.green, size: 28),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _C.text,
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 10,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: _C.orange),
                        const SizedBox(width: 2),
                        Text(
                          ratingText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            tripsText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: _C.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _C.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_shipping_outlined, color: _C.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicleNameText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        vehicleSubText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: _C.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _Pill(text: pillText, color: _C.blue),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                isVerified ? Icons.verified_outlined : Icons.lock_outline,
                size: 18,
                color: isVerified ? _C.green : Colors.orange,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isVerified
                      ? (online
                            ? 'TRANSPORTER AVAILABLE for loads'
                            : 'TRANSPORTER OFFLINE')
                      : 'TRANSPORTER AVAILABILITY LOCKED (KYC Required)',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isVerified ? _C.text : Colors.orange.shade800,
                  ),
                ),
              ),
              Switch(
                value: online && isVerified,
                activeThumbColor: _C.green,
                onChanged: onToggle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Stats
class _StatsGrid extends StatelessWidget {
  final LogisticsDashboardViewModel vm;
  const _StatsGrid({required this.vm});

  @override
  Widget build(BuildContext context) {
    final hasDeliveries = vm.profile != null && vm.profile!.deliveriesCount > 0;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.5,
      children: [
        _StatCard(
          label: 'DOCKYM WALLET',
          value: 'NPR ${vm.totalWalletBalance.toStringAsFixed(0)}',
          sub: vm.totalWalletBalance > 0 ? '↑ Settlement Ready' : '0 Settlements',
          subColor: vm.totalWalletBalance > 0 ? _C.green : _C.muted,
        ),
        _StatCard(
          label: 'ACTIVE TRIP',
          value: '${vm.activeTripCount} In-Transit',
          sub: vm.activeTripCount > 0 ? 'On schedule' : 'Standby',
          subColor: vm.activeTripCount > 0 ? _C.green : _C.muted,
        ),
        _StatCard(
          label: 'FREIGHT REGION',
          value: '${vm.availableLoadsCount} Fair Loads',
          sub: vm.availableLoadsCount > 0
              ? '+${vm.availableLoadsCount} Available'
              : 'No Active Loads',
          subColor: vm.availableLoadsCount > 0 ? _C.green : _C.muted,
        ),
        _StatCard(
          label: 'ON-TIME SCORE',
          value: hasDeliveries ? '${vm.onTimeScore.toStringAsFixed(1)}%' : '0.0%',
          sub: hasDeliveries ? 'Top Tier Rating' : 'New Transporter',
          subColor: hasDeliveries ? _C.green : _C.muted,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color subColor;
  const _StatCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: _C.muted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: _C.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: subColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BidCard extends StatelessWidget {
  final String title;
  final String? meta;
  final String? tag;
  final String from;
  final String to;
  final String distance;
  final String price;
  final String priceLabel;
  final String primaryLabel;
  final String? secondaryLabel;
  final bool showCallIcon;
  final VoidCallback? onAccept;

  const _BidCard({
    required this.title,
    this.meta,
    this.tag,
    required this.from,
    required this.to,
    required this.distance,
    required this.price,
    required this.priceLabel,
    required this.primaryLabel,
    this.secondaryLabel,
    this.showCallIcon = false,
    this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _C.text,
                  ),
                ),
              ),
              if (tag != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _C.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tag!,
                    style: const TextStyle(
                      color: _C.red,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          if (meta != null) ...[
            const SizedBox(height: 2),
            Text(
              meta!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: _C.muted),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.trip_origin, size: 12, color: _C.green),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  from,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(left: 5),
            child: SizedBox(
              height: 10,
              child: VerticalDivider(color: _C.border, thickness: 2),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.place, size: 12, color: _C.red),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  to,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            distance,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: _C.muted),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    priceLabel,
                    style: const TextStyle(fontSize: 10, color: _C.muted),
                  ),
                  Text(
                    price,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: _C.green,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (secondaryLabel != null) ...[
                    OutlinedButton(
                      onPressed: onAccept,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _C.text,
                        side: const BorderSide(color: _C.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      child: Text(
                        secondaryLabel!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _C.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      primaryLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (showCallIcon) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _C.greenLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.phone, size: 16, color: _C.green),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MilkBidCard extends StatelessWidget {
  const _MilkBidCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                '2,500 L Chilled Bulk Milk (Insulated Tanker)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _C.text,
                ),
              ),
              _Pill(text: 'Cold Chain', color: _C.blue),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Daily Route • Chitwan Dairy Complex → Kathmandu Valley',
            style: TextStyle(fontSize: 11, color: _C.muted),
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Icon(Icons.trip_origin, size: 12, color: _C.green),
              SizedBox(width: 6),
              Text(
                'Bharatpur, Chitwan',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(left: 5),
            child: SizedBox(
              height: 10,
              child: VerticalDivider(color: _C.border, thickness: 2),
            ),
          ),
          Row(
            children: const [
              Icon(Icons.place, size: 12, color: _C.red),
              SizedBox(width: 6),
              Text(
                'Lalitpur Milk Scheme',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Per Litre Rate',
                    style: TextStyle(fontSize: 10, color: _C.muted),
                  ),
                  Text(
                    'NPR 4.5 / L',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: _C.green,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: _C.greenLight,
                  foregroundColor: _C.green,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                child: const Text(
                  'Contract Bid',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettlementTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  const _SettlementTile({
    required this.title,
    required this.subtitle,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _C.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: _C.muted),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: _C.green,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const _SectionHeader({required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _C.text,
                  letterSpacing: 0.5,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: const TextStyle(fontSize: 11, color: _C.muted),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  const _Card({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      child: child,
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const _Pill({required this.text, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 8, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
