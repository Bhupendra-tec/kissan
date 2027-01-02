import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

import '../../kyc/shared/theme/kyc_theme.dart';
import '../../kyc/shared/screens/universal_kyc_screen.dart';
import '../../kyc/shared/widgets/kyc_alert_banner.dart';
import '../../kyc/shared/widgets/kyc_dialog.dart';
import '../../kyc/wholesaler/wholesaler_kyc_repository.dart';
import '../../authentication/presentation/providers/auth_provider.dart';
import '../../wholesaler/viewmodel/warehouse_viewmodel.dart';
import '../../wholesaler/viewmodel/wholesaler_dashboard_viewmodel.dart';
import '../../wholesaler/model/stock_movement_model.dart';
import '../../wholesaler/screens/warehouse_management_screen.dart';
import 'wholesale_trading_screen.dart';
import 'price_negotiation_screen.dart';
import 'wholesale_management_screen.dart';

class WholesalerDashboardScreen extends StatelessWidget {
  const WholesalerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WarehouseViewModel(wholesalerId: uid),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final vm = WholesalerDashboardViewModel();
            if (uid.isNotEmpty) {
              vm.initialize(uid);
            }
            return vm;
          },
        ),
      ],
      child: const _WholesalerDashboardView(),
    );
  }
}

class _WholesalerDashboardView extends StatefulWidget {
  const _WholesalerDashboardView();

  @override
  State<_WholesalerDashboardView> createState() => _WholesalerDashboardViewState();
}

class _WholesalerDashboardViewState extends State<_WholesalerDashboardView> {
  KYCVerificationStatus _status = KYCVerificationStatus.unverified;
  bool _prompted = false;
  final WholesalerKYCRepository _kycRepo = WholesalerKYCRepository();

  @override
  void initState() {
    super.initState();
    // Initialize KYC status from Firestore
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.appUser != null) {
        _kycRepo.initialize(auth.appUser!.uid).then((_) {
          if (mounted) {
            setState(() {
              _status = _kycRepo.status;
            });
            _maybePromptKyc();
          }
        });
      } else {
        _maybePromptKyc();
      }
    });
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
    _kycRepo.updateStatus(newStatus);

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
    final warehouseVm = Provider.of<WarehouseViewModel>(context);
    final wholesalerVm = Provider.of<WholesalerDashboardViewModel>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    final uid = authProvider.appUser?.uid ?? authProvider.firebaseUser?.uid;
    if (uid != null && uid.isNotEmpty) {
      wholesalerVm.initialize(uid);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: Text(
          (wholesalerVm.profile?.companyName.isNotEmpty ?? false)
              ? wholesalerVm.profile!.companyName
              : 'Wholesaler Dashboard',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0F7D3A), // Kissan Green
        elevation: 0,
        actions: [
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
                  KYCStatusAlertBanner(
                    status: _status,
                    onClickHere: _openWholesalerKYCScreen,
                  ),
                  const SizedBox(height: 16),
                  _buildOverviewGrid(wholesalerVm),
                  const SizedBox(height: 16),
                  _buildWarehouseOverviewCard(context, warehouseVm),
                  const SizedBox(height: 24),
                  const Text('Dashboard Modules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  // Feature Modules Navigation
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

                  // Recent Deliveries & Transactions
                  const Text(
                    'Recent Deliveries & Transactions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildRecentTransactions(wholesalerVm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarehouseOverviewCard(BuildContext context, WarehouseViewModel warehouseVm) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.warehouse, color: Color(0xFF0F7D3A), size: 20),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Warehouse Summary',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(
                          value: warehouseVm,
                          child: const WarehouseManagementScreen(),
                        ),
                      ),
                    );
                  },
                  child: const Text('Manage', style: TextStyle(color: Color(0xFF0F7D3A), fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(child: _buildSummaryMetric('Warehouses', '${warehouseVm.totalWarehouses}')),
                Expanded(child: _buildSummaryMetric('Total Cap.', '${warehouseVm.totalCapacityTonnes.toStringAsFixed(0)} T')),
                Expanded(child: _buildSummaryMetric('Occupied', '${warehouseVm.occupiedCapacityTonnes.toStringAsFixed(0)} T')),
                Expanded(child: _buildSummaryMetric('Available', '${warehouseVm.availableCapacityTonnes.toStringAsFixed(0)} T')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Storage Utilization: ${warehouseVm.overallUtilization.toStringAsFixed(1)}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: warehouseVm.totalCapacityTonnes > 0 ? warehouseVm.occupiedCapacityTonnes / warehouseVm.totalCapacityTonnes : 0.0,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0F7D3A)),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryMetric(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87), textAlign: TextAlign.center),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _buildOverviewGrid(WholesalerDashboardViewModel vm) {
    final volStr = '${vm.totalProcurementVolume.toStringAsFixed(0)} MT';
    final rfqStr = '${vm.activeRfqsCount}';
    final negStr = '${vm.pendingNegotiationsCount}';
    final contractStr = '${vm.activeContractsCount}';

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Procurement Volume', volStr, Icons.inventory_2),
        _buildStatCard('Active RFQs', rfqStr, Icons.request_quote),
        _buildStatCard('Pending Negotiation', negStr, Icons.pending_actions),
        _buildStatCard('Active Contracts', contractStr, Icons.description),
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

  Widget _buildRecentTransactions(WholesalerDashboardViewModel vm) {
    if (vm.isTransactionsLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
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

    if (vm.errorMessage != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(12),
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

    if (vm.recentTransactions.isEmpty) {
      // Default sample fallback when stock movements / transactions collection is empty
      final fallbackTxns = [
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

      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: fallbackTxns.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final t = fallbackTxns[index];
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

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: vm.recentTransactions.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = vm.recentTransactions[index];
          final dateStr = item.movementDate != null
              ? '${item.movementDate!.day}/${item.movementDate!.month}/${item.movementDate!.year}'
              : 'Recently';

          final isReceived = item.movementType.toLowerCase() == 'received';
          final statusLabel = item.status.isNotEmpty
              ? (item.status[0].toUpperCase() + item.status.substring(1))
              : 'Confirmed';

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: isReceived
                  ? const Color(0xFFD7EBDD)
                  : Colors.amber.shade100,
              child: Icon(
                isReceived ? Icons.agriculture : Icons.local_shipping,
                color: isReceived ? const Color(0xFF0F7D3A) : Colors.amber.shade800,
              ),
            ),
            title: Text(
              item.product.isNotEmpty ? item.product : 'Agricultural Produce',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('${item.quantityTonnes.toStringAsFixed(0)} MT • $dateStr'),
            trailing: Chip(
              label: Text(
                statusLabel,
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
              backgroundColor: item.status.toLowerCase() == 'confirmed'
                  ? Colors.green
                  : Colors.orange,
            ),
          );
        },
      ),
    );
  }
}
