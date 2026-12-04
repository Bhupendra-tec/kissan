import 'dart:io';

import 'package:flutter/material.dart';

import '../../../shared/state/profile_avatar_store.dart';
import '../../../shared/widgets/app_bottom_nav_bar.dart';
import '../../kyc/shared/theme/kyc_theme.dart';
import '../../market/screens/marketplace_screen.dart';
import '../models/logistics_session.dart';
import 'driver_profile.dart';

class _C {
  static const bg = Color(0xFFF5F8F6);
  static const card = Colors.white;
  static const border = Color(0xFFE3EAE6);
  static const text = Color(0xFF16231C);
  static const muted = Color(0xFF6F7C75);

  static const green = Color(0xFF1E7B4B);
  static const greenDark = Color(0xFF14613A);
  static const greenLight = Color(0xFFE6F3EB);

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
  int _selectedIndex = 0;
  bool _online = true;
  late KYCVerificationStatus _status;

  /// Name entered on the signup/login page, first letter capitalised.
  String get _displayName {
    final raw = LogisticsSession.instance.user?.name.trim() ?? '';
    final name = raw.isEmpty ? 'Logistics Partner' : raw;
    return name[0].toUpperCase() + name.substring(1);
  }

  @override
  void initState() {
    super.initState();
    _status = KYCVerificationStatus.verified;
    ProfileAvatarStore.instance.addListener(_onChange);
  }

  @override
  void dispose() {
    ProfileAvatarStore.instance.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  void _onStatusTap(KYCVerificationStatus target) {
    if (target == KYCVerificationStatus.verified) {
      setState(() => _status = target);
    } else {
      Navigator.pop(context, target);
    }
  }

  Widget _buildStatusBar() {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Text(
            'Logistics KYC:',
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
          color: isSelected ? KYCDashboardTheme.primaryBlue : Colors.white12,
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
    return Scaffold(
      backgroundColor: _C.bg,
      // Reusable component: index 0 = Home
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return Column(
          children: [
            _buildStatusBar(),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _TopBar(name: _displayName),
                  const SizedBox(height: 14),
                  _ProfileCard(
                    name: _displayName,
                    online: _online,
                    onToggle: (v) => setState(() => _online = v),
                  ),
                  const SizedBox(height: 12),
                  const _StatsGrid(),
                  const SizedBox(height: 16),
                  const _ActiveMissionCard(),
                  const SizedBox(height: 20),
                  const _SectionHeader(title: 'Highway Operations'),
                  const SizedBox(height: 10),
                  const _HighwayOps(),
                  const SizedBox(height: 20),
                  _SectionHeader(
                    title: 'Available Freight Bids',
                    subtitle: 'Onboard & Ready Freight Queue',
                    trailing: GestureDetector(
                      onTap: () {},
                      child: const Text('See All (8) →',
                          style: TextStyle(
                              color: _C.green,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _BidCard(
                    title: '3.5 MT Sona Mansuli Paddy',
                    meta: 'Dry Cereal Grains • Loading Today: 3:00 PM',
                    from: 'Parsa (Birgunj)',
                    to: 'Narayanghat',
                    distance: 'Distance: 98 km • Highway',
                    price: 'NPR 9,200',
                    priceLabel: 'Guaranteed Pay',
                    primaryLabel: 'Accept Bid',
                    secondaryLabel: 'Counter Rate',
                  ),
                  const SizedBox(height: 10),
                  const _BidCard(
                    title: '5 MT Seed Potatoes (Highland)',
                    tag: 'Urgent Local',
                    from: 'Palung, Makwanpur',
                    to: 'Balaju',
                    distance: 'Distance: 24 km • Ghat Road',
                    price: 'NPR 14,500',
                    priceLabel: 'Base Offer',
                    primaryLabel: 'Place Bid (Book)',
                    showCallIcon: true,
                  ),
                  const SizedBox(height: 10),
                  const _MilkBidCard(),
                  const SizedBox(height: 20),
                  const _SectionHeader(
                    title: 'Recent Settlements',
                    trailing: Text('Direct Bank Auto-Transfer',
                        style: TextStyle(color: _C.muted, fontSize: 11)),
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
          ],
        );
      case 1:
        return const MarketplaceScreen();
      case 3:
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline, size: 75, color: Color(0xFF15963F)),
              SizedBox(height: 18),
              Text('Community',
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Connect with the Kissan community',
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
            ],
          ),
        );
      case 4:
        return const DriverProfilePage();
      default:
        return const SizedBox.shrink();
    }
  }
}

// ---------------------------------------------------------------------------
// Top bar + profile
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  final String name;
  const _TopBar({required this.name});

  @override
  Widget build(BuildContext context) {
    final avatarPath = ProfileAvatarStore.instance.avatarPath;
    final hasAvatar =
        avatarPath != null && avatarPath.isNotEmpty && File(avatarPath).existsSync();
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: _C.greenLight,
          backgroundImage: hasAvatar ? FileImage(File(avatarPath)) : null,
          child: hasAvatar
              ? null
              : const Icon(Icons.local_shipping, color: _C.green, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Namaste, $name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _C.text)),
              const Text('NVC Active',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: _C.muted)),
            ],
          ),
        ),
        const _Pill(text: 'ONLINE', color: _C.green, icon: Icons.circle),
        const SizedBox(width: 8),
        _RoundIcon(icon: Icons.notifications_none, showDot: true, onTap: () {}),
        const SizedBox(width: 6),
        _RoundIcon(icon: Icons.menu, onTap: () {}),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final bool showDot;
  final VoidCallback onTap;
  const _RoundIcon(
      {required this.icon, required this.onTap, this.showDot = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: _C.border),
            ),
            child: Icon(icon, size: 20, color: _C.text),
          ),
          if (showDot)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _C.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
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
  const _ProfileCard(
      {required this.online, required this.onToggle, required this.name});

  @override
  Widget build(BuildContext context) {
    final avatarPath = ProfileAvatarStore.instance.avatarPath;
    final hasAvatar =
        avatarPath != null && avatarPath.isNotEmpty && File(avatarPath).existsSync();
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
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _C.text)),
                    SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.star, size: 14, color: _C.orange),
                        SizedBox(width: 2),
                        Text('4.8',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text('256 Trips Done',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12, color: _C.muted)),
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
                      Text('Tata 709 LPT • 4-Ton Carrier',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      Text('Dry Reel • Tarpaulin Wired',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: _C.muted)),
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
              const Icon(Icons.verified_outlined, size: 18, color: _C.green),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  online
                      ? 'TRANSPORTER AVAILABLE for loads'
                      : 'TRANSPORTER OFFLINE',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _C.text),
                ),
              ),
              Switch(
                value: online,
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
          value: '99.2%',
          sub: 'Grade Star Carrier',
          subColor: _C.orange,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, sub;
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
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w700,
                  color: _C.muted)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: const TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w800, color: _C.text)),
          ),
          const SizedBox(height: 4),
          Text(sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: subColor)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Active mission
// ---------------------------------------------------------------------------
class _ActiveMissionCard extends StatelessWidget {
  const _ActiveMissionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dark banner
          Container(
            color: _C.greenDark,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.radio_button_checked,
                    color: Colors.white, size: 14),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text('ACTIVE MISSION • LIVE ROUTE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4)),
                ),
                const SizedBox(width: 6),
                const _Pill(
                    text: 'Priority Perishable',
                    color: _C.orange,
                    filled: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Text('8 MT Tomatoes & Greens',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: _C.text)),
                    ),
                    const SizedBox(width: 8),
                    const _Pill(
                        text: 'Cool Chain Temp: 14°C',
                        color: _C.red,
                        icon: Icons.ac_unit),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('Consignor: Pokhara Organic Farm Co-op',
                    style: TextStyle(fontSize: 12, color: _C.muted)),
                const SizedBox(height: 12),
                const _RouteTimeline(),
                const SizedBox(height: 12),
                const _ProgressBlock(),
                const SizedBox(height: 12),
                const _MapPlaceholder(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: const Text('Open GPS Map'),
                        style: _filledGreen(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.call_outlined, size: 18),
                        label: const Text('Call Receiver'),
                        style: _outlinedGreen(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteTimeline extends StatelessWidget {
  const _RouteTimeline();

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c, {bool hollow = false}) => Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: hollow ? Colors.white : c,
            shape: BoxShape.circle,
            border: Border.all(color: c, width: 2),
          ),
        );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              const SizedBox(height: 4),
              dot(_C.green),
              Expanded(
                child: Container(width: 2, color: _C.border),
              ),
              dot(_C.red, hollow: true),
              const SizedBox(height: 4),
            ],
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ORIGIN (LOADED 06:30 AM)',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: _C.muted)),
                Text('Pokhara Agri-Hub, Kaski',
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _C.text)),
                SizedBox(height: 12),
                Text('FINAL DROP • ETA 11:45 AM',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: _C.muted)),
                Text('Kalimati Wholesale Mandi, Kathmandu',
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _C.text)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBlock extends StatelessWidget {
  const _ProgressBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.location_on, size: 14, color: _C.green),
            const SizedBox(width: 4),
            const Expanded(
              child: Text('Gandaki Checkpost (42 km/h)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            const Text('152 km / 210 km (66%)',
                style: TextStyle(fontSize: 11, color: _C.muted)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: const LinearProgressIndicator(
            value: 0.66,
            minHeight: 8,
            backgroundColor: _C.greenLight,
            color: _C.green,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('Highway Traffic: ',
                        style: TextStyle(fontSize: 11.5, color: _C.muted)),
                    Text('Normal',
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _C.green)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('Target Mand. Arrival: ',
                        style: TextStyle(fontSize: 11.5, color: _C.muted)),
                    Text('11:45 AM',
                        style: TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    // Replace with GoogleMap / flutter_map / a static map image.
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFDDEBE2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          const Center(
              child: Icon(Icons.map_outlined,
                  size: 44, color: Color(0xFFA9C8B6))),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_shipping, size: 12, color: _C.green),
                  SizedBox(width: 4),
                  Flexible(
                    child: Text('Prithvi Highway Toll Gate Approaching',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10.5)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Highway operations
// ---------------------------------------------------------------------------
class _HighwayOps extends StatelessWidget {
  const _HighwayOps();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: _OpTile(
                icon: Icons.qr_code_scanner,
                label: 'Drum QR Digital\n(Biometric)')),
        const SizedBox(width: 8),
        Expanded(
            child: _OpTile(
                icon: Icons.scale_outlined, label: 'Toll & Weight/Cargo')),
        const SizedBox(width: 8),
        Expanded(
            child:
                _OpTile(icon: Icons.history_edu_outlined, label: 'Dress & Trip Log')),
      ],
    );
  }
}

class _OpTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const _OpTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return _Card(
      onTap: () {},
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _C.greenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _C.green, size: 20),
          ),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 10.5, fontWeight: FontWeight.w700, color: _C.text)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Freight bids
// ---------------------------------------------------------------------------
class _BidCard extends StatelessWidget {
  final String title, from, to, distance, price, priceLabel, primaryLabel;
  final String? meta, tag, secondaryLabel;
  final bool showCallIcon;

  const _BidCard({
    required this.title,
    required this.from,
    required this.to,
    required this.distance,
    required this.price,
    required this.priceLabel,
    required this.primaryLabel,
    this.meta,
    this.tag,
    this.secondaryLabel,
    this.showCallIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _C.text)),
              ),
              if (tag != null) ...[
                const SizedBox(width: 8),
                _Pill(text: tag!, color: _C.red),
              ],
            ],
          ),
          if (meta != null) ...[
            const SizedBox(height: 2),
            Text(meta!, style: const TextStyle(fontSize: 11.5, color: _C.muted)),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _C.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(from,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700)),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(Icons.arrow_forward,
                                size: 14, color: _C.green),
                          ),
                          Flexible(
                            child: Text(to,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(distance,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: _C.muted)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(price,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: _C.green)),
                    Text(priceLabel,
                        style: const TextStyle(fontSize: 10.5, color: _C.muted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  onPressed: () {},
                  style: _filledGreen(),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(primaryLabel),
                  ),
                ),
              ),
              if (secondaryLabel != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: _outlinedGreen(),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(secondaryLabel!),
                    ),
                  ),
                ),
              ],
              if (showCallIcon) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 46,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: _outlinedGreen().copyWith(
                      padding:
                          const WidgetStatePropertyAll(EdgeInsets.zero),
                    ),
                    child: const Icon(Icons.call_outlined, size: 20),
                  ),
                ),
              ],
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
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _C.greenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.local_drink_outlined, color: _C.green),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1,200 L Fresh Milk Cans',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: _C.text)),
                SizedBox(height: 2),
                Text('Insulated Carrier Needed • Kavre → Dharmpur Dairy',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: _C.muted)),
                SizedBox(height: 4),
                Text('Est. NPR 7,800',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _C.green)),
              ],
            ),
          ),
          const SizedBox(width: 4),
          TextButton(
            onPressed: () {},
            child: const Text('View Lane Specs',
                style: TextStyle(fontSize: 11.5, color: _C.green)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Settlements
// ---------------------------------------------------------------------------
class _SettlementTile extends StatelessWidget {
  final String title, subtitle, amount;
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
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _C.greenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.account_balance_outlined,
                color: _C.green, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: _C.muted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(amount,
              style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: _C.green)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------
ButtonStyle _filledGreen() => ElevatedButton.styleFrom(
      backgroundColor: _C.green,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );

ButtonStyle _outlinedGreen() => OutlinedButton.styleFrom(
      foregroundColor: _C.green,
      side: const BorderSide(color: _C.green),
      padding: const EdgeInsets.symmetric(vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const _SectionHeader({required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _C.text)),
              if (subtitle != null)
                Text(subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: _C.muted)),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool filled;
  const _Pill({
    required this.text,
    required this.color,
    this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled
            ? color
            : Color.alphaBlend(color.withAlpha(30), Colors.white),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _C.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _C.border),
          ),
          child: child,
        ),
      ),
    );
  }
}