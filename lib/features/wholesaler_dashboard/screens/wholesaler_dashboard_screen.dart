import 'package:flutter/material.dart';
import 'package:kissan/features/chat/screens/chat_list_screen.dart';

import '../../kyc/shared/theme/kyc_theme.dart';
import '../../kyc/shared/widgets/kyc_alert_banner.dart';
import '../../kyc/shared/widgets/kyc_dialog.dart';
import '../../kyc/shared/screens/universal_kyc_screen.dart';
import '../../kyc/wholesaler/wholesaler_kyc_repository.dart';
import 'wholesale_trading_screen.dart';
import 'price_negotiation_screen.dart';
import 'wholesale_management_screen.dart';

class WholesalerDashboardScreen extends StatefulWidget {
  const WholesalerDashboardScreen({super.key});

  @override
  State<WholesalerDashboardScreen> createState() =>
      _WholesalerDashboardScreenState();
}

class _WholesalerDashboardScreenState extends State<WholesalerDashboardScreen> {
  KYCVerificationStatus _status = KYCVerificationStatus.unverified;
  bool _prompted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePromptKyc());
  }

  void _maybePromptKyc() {
    if (_prompted) return;
    _prompted = true;
    if (_status == KYCVerificationStatus.unverified) {
      _showKYCPopupDialog();
    }
  }

  void _showKYCPopupDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return KYCVerificationDialog(
          onLater: () => Navigator.pop(context),
          onClickHere: () {
            Navigator.pop(context);
            _openWholesalerKYCScreen();
          },
        );
      },
    );
  }

  Future<void> _openWholesalerKYCScreen() async {
    final result = await Navigator.push<KYCVerificationStatus?>(
      context,
      MaterialPageRoute(builder: (context) => const UniversalKycScreen()),
    );

    if (result != null && mounted) {
      setState(() {
        _status = result;
      });
      if (result == KYCVerificationStatus.submitted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Wholesaler KYC verification request submitted. Waiting for admin approval.',
            ),
            backgroundColor: Color(0xFFD97706),
            duration: Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _toggleTestStatus(KYCVerificationStatus newStatus) {
    setState(() {
      _status = newStatus;
    });
    WholesalerKYCRepository().updateStatus(newStatus);

    if (newStatus == KYCVerificationStatus.verified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Wholesaler KYC Verified! Full procurement & escrow unlocked.',
          ),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }

  void _showRestrictedActionDialog(String featureName) {
    final isSubmitted = _status == KYCVerificationStatus.submitted;
    final message = isSubmitted
        ? 'Your KYC verification is currently under review. Access to $featureName will become available after administrator approval.'
        : 'Complete your KYC verification to access $featureName.';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.lock_outline, color: Colors.orange, size: 24),
            const SizedBox(width: 8),
            Text('$featureName Locked'),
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
              _openWholesalerKYCScreen();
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

  Widget _buildStatusBar() {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Text(
            'Wholesaler KYC Mode:',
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
      onTap: () => _toggleTestStatus(targetStatus),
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
    final isVerified = _status == KYCVerificationStatus.verified;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text(
          'Wholesaler Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0F7D3A), // Kissan Green
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Chats',
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatListScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatusBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KYC Status Alert Banner
                  KYCStatusAlertBanner(
                    status: _status,
                    onClickHere: _openWholesalerKYCScreen,
                  ),
                  const SizedBox(height: 16),

                  // Overview Cards
                  _buildOverviewGrid(),
                  const SizedBox(height: 24),

                  // Feature Modules Navigation
                  const Text(
                    'Dashboard Modules',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildModuleCard(
                    context,
                    'Wholesale Trading & RFQ',
                    isVerified
                        ? 'Bulk crop listings, RFQs, staged allocation & messaging.'
                        : 'Locked — Complete KYC to access trading',
                    Icons.storefront,
                    const WholesaleTradingScreen(),
                    isVerified,
                  ),
                  const SizedBox(height: 12),
                  _buildModuleCard(
                    context,
                    'Price Negotiation & Contracts',
                    isVerified
                        ? 'Real-time counter offers, allocation & pre-harvest contracts.'
                        : 'Locked — Complete KYC to access contracts',
                    Icons.handshake,
                    const PriceNegotiationScreen(),
                    isVerified,
                  ),
                  const SizedBox(height: 12),
                  _buildModuleCard(
                    context,
                    'Wholesale Management',
                    isVerified
                        ? 'Trade lifecycle, procurement archive & supplier hub.'
                        : 'Locked — Complete KYC to access management',
                    Icons.dashboard_customize,
                    const WholesaleManagementScreen(),
                    isVerified,
                  ),

                  const SizedBox(height: 24),

                  // Recent Transactions (Mock)
                  const Text(
                    'Recent Deliveries & Transactions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildRecentTransactions(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Procurement Volume', '1,850 MT', Icons.inventory_2),
        _buildStatCard('Active RFQs', '12', Icons.request_quote),
        _buildStatCard('Pending Negotiation', '5', Icons.pending_actions),
        _buildStatCard('Active Contracts', '8', Icons.description),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFF0F7D3A), size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Widget targetScreen,
    bool isVerified,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isVerified
              ? Colors.grey.shade200
              : Colors.orange.withValues(alpha: 0.5),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isVerified
                ? const Color(0xFF0F7D3A).withValues(alpha: 0.1)
                : Colors.orange.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isVerified ? const Color(0xFF0F7D3A) : Colors.orange,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            if (!isVerified)
              const Icon(Icons.lock, size: 16, color: Colors.orange),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            subtitle,
            style: TextStyle(
              color: isVerified ? Colors.grey.shade600 : Colors.orange.shade800,
              fontSize: 12,
            ),
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          if (!isVerified) {
            _showRestrictedActionDialog(title);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => targetScreen),
            );
          }
        },
      ),
    );
  }

  Widget _buildRecentTransactions() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final transactions = [
            {
              'crop': 'Premium Tomatoes',
              'qty': '12 MT',
              'status': 'Delivered',
              'time': '2 hours ago',
            },
            {
              'crop': 'Basmati Rice',
              'qty': '50 MT',
              'status': 'In Transit',
              'time': '5 hours ago',
            },
            {
              'crop': 'Potatoes',
              'qty': '30 MT',
              'status': 'Pledged',
              'time': '1 day ago',
            },
          ];
          final t = transactions[index];
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFD7EBDD),
              child: Icon(Icons.agriculture, color: Color(0xFF0F7D3A)),
            ),
            title: Text(
              t['crop']!,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('${t['qty']} • ${t['time']}'),
            trailing: Chip(
              label: Text(
                t['status']!,
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
              backgroundColor: t['status'] == 'Delivered'
                  ? Colors.green
                  : (t['status'] == 'In Transit' ? Colors.blue : Colors.orange),
            ),
          );
        },
      ),
    );
  }
}
