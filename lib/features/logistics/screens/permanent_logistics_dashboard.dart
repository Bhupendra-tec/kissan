import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kissan/features/chat/screens/chat_list_screen.dart';

import '../../../shared/state/profile_avatar_store.dart';
import '../../kyc/shared/theme/kyc_theme.dart';
import '../../kyc/shared/widgets/kyc_alert_banner.dart';
import '../../kyc/shared/widgets/kyc_dialog.dart';
import '../models/logistics_session.dart';
import '../../kyc/shared/screens/universal_kyc_screen.dart';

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

class TransporterDashboardPage extends StatefulWidget {
  const TransporterDashboardPage({super.key});

  @override
  State<TransporterDashboardPage> createState() =>
      _TransporterDashboardPageState();
}

class _TransporterDashboardPageState extends State<TransporterDashboardPage> {
  bool _online = true;
  late KYCVerificationStatus _status;
  bool _prompted = false;

  /// Name entered on the signup/login page, first letter capitalised.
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
    final isVerified = _status == KYCVerificationStatus.verified;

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
                    _Greeting(name: _displayName),
                    const SizedBox(height: 16),

                    _ProfileCard(
                      name: _displayName,
                      online: _online && isVerified,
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
                          subtitle: 'See All (8)',
                          isRestricted: !isVerified,
                          onTap: () =>
                              _onFeatureTap('Freight Bids', !isVerified),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const _StatsGrid(),
                    const SizedBox(height: 20),
                    const _ActiveMissionCard(),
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
                        child: const Text(
                          'See All (8) →',
                          style: TextStyle(
                            color: _C.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _BidCard(
                      title: '3.5 MT Sona Mansuli Paddy',
                      meta: 'Dry Cereal Grains • Loading Today: 3:00 PM',
                      from: 'Parsa (Birgunj)',
                      to: 'Narayanghat',
                      distance: 'Distance: 98 km • Highway',
                      price: 'NPR 9,200',
                      priceLabel: 'Guaranteed Pay',
                      primaryLabel: 'Accept Bid',
                      secondaryLabel: 'Counter Rate',
                      onAccept: () {
                        if (!isVerified) {
                          _showRestrictedActionDialog();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bid accepted successfully!'),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    _BidCard(
                      title: '5 MT Seed Potatoes (Highland)',
                      tag: 'Urgent Local',
                      from: 'Palung, Makwanpur',
                      to: 'Balaju',
                      distance: 'Distance: 24 km • Ghat Road',
                      price: 'NPR 14,500',
                      priceLabel: 'Base Offer',
                      primaryLabel: 'Place Bid (Book)',
                      showCallIcon: true,
                      onAccept: () {
                        if (!isVerified) {
                          _showRestrictedActionDialog();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bid booked successfully!'),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    const _MilkBidCard(),
                    const SizedBox(height: 20),
                    const _SectionHeader(
                      title: 'Recent Settlements',
                      trailing: Text(
                        'Direct Bank Auto-Transfer',
                        style: TextStyle(color: _C.muted, fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _SettlementTile(
                      title: 'Trip #TRIP-8831: Gorkha Agri Hub',
                      subtitle: 'Yesterday • Credited to NIC Asia A/C',
                      amount: '+NPR 18,200',
                    ),
                    const SizedBox(height: 8),
                    const _SettlementTile(
                      title: 'Trip #TRIP-8790: Dumsull Hotel Supply',
                      subtitle: '14 Oct 2023 • Cleared Receivable',
                      amount: '+NPR 6,400',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar (same arrangement as the farmer/buyer dashboards)
// ---------------------------------------------------------------------------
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
            IconButton(
              tooltip: 'Chats',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatListScreen()),
                );
              },
              icon: const Icon(
                Icons.chat_bubble_outline,
                color: Color(0xFF15963F),
              ),
            ),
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

// ---------------------------------------------------------------------------
// Greeting (transporter name, ONLINE pill on the right)
// ---------------------------------------------------------------------------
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

// ---------------------------------------------------------------------------
// Weather card (same as the farmer/buyer dashboards)
// ---------------------------------------------------------------------------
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
  final bool isVerified;
  const _ProfileCard({
    required this.online,
    required this.onToggle,
    required this.name,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context) {
    final avatarPath = ProfileAvatarStore.instance.avatarPath;
    final hasAvatar =
        avatarPath != null &&
        avatarPath.isNotEmpty &&
        File(avatarPath).existsSync();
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
                        Icon(Icons.star, size: 14, color: _C.orange),
                        const SizedBox(width: 2),
                        const Text(
                          '4.8',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            '256 Trips Done',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: _C.muted),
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tata 709 LPT • 4-Ton Carrier',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Dry Reel • Tarpaulin Wired',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: _C.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const _Pill(text: '10-Wheeler Ready', color: _C.blue),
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

// ---------------------------------------------------------------------------
// Stats
// ---------------------------------------------------------------------------
class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.5,
      children: const [
        _StatCard(
          label: 'DOCKYM WALLET',
          value: 'NPR 28,450',
          sub: '↑ Settlement Ready',
          subColor: _C.green,
        ),
        _StatCard(
          label: 'ACTIVE TRIP',
          value: '1 In-Transit',
          sub: 'On schedule',
          subColor: _C.muted,
        ),
        _StatCard(
          label: 'FREIGHT REGION',
          value: '8 Fair Loads',
          sub: '+14 Earnings',
          subColor: _C.green,
        ),
        _StatCard(
          label: 'ON-TIME SCORE',
          value: '99.4%',
          sub: 'Top Tier Rating',
          subColor: _C.green,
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

class _ActiveMissionCard extends StatelessWidget {
  const _ActiveMissionCard();

  @override
  Widget build(BuildContext context) {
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
                  'TRIP #TRIP-8831',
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
            'Gorkha Agro Hub → Kalimati Wholesale Hub',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: const [
              Icon(Icons.location_on, color: Colors.amber, size: 14),
              SizedBox(width: 4),
              Text(
                'Current: Malekhu Highway Checkpost',
                style: TextStyle(color: Colors.white70, fontSize: 12),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'ETA: 1 hr 45 min',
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
        if (trailing != null) trailing!,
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
