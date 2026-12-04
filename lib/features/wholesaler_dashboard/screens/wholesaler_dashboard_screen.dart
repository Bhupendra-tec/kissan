import 'package:flutter/material.dart';
import 'wholesale_trading_screen.dart';
import 'price_negotiation_screen.dart';
import 'wholesale_management_screen.dart';

class WholesalerDashboardScreen extends StatelessWidget {
  const WholesalerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text('Wholesaler Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0F7D3A), // Kissan Green
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_active, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Cards
            _buildOverviewGrid(),
            const SizedBox(height: 24),

            // Feature Modules Navigation
            const Text('Dashboard Modules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildModuleCard(
              context,
              'Wholesale Trading & RFQ',
              'Bulk crop listings, RFQs, staged allocation & messaging.',
              Icons.storefront,
              const WholesaleTradingScreen(),
            ),
            const SizedBox(height: 12),
            _buildModuleCard(
              context,
              'Price Negotiation & Contracts',
              'Real-time counter offers, allocation & pre-harvest contracts.',
              Icons.handshake,
              const PriceNegotiationScreen(),
            ),
            const SizedBox(height: 12),
            _buildModuleCard(
              context,
              'Wholesale Management',
              'Trade lifecycle, procurement archive & supplier hub.',
              Icons.dashboard_customize,
              const WholesaleManagementScreen(),
            ),

            const SizedBox(height: 24),

            // Recent Transactions (Mock)
            const Text('Recent Deliveries & Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildRecentTransactions(),
          ],
        ),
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
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildModuleCard(BuildContext context, String title, String subtitle, IconData icon, Widget targetScreen) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F7D3A).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF0F7D3A)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen));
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
            {'crop': 'Premium Tomatoes', 'qty': '12 MT', 'status': 'Delivered', 'time': '2 hours ago'},
            {'crop': 'Basmati Rice', 'qty': '50 MT', 'status': 'In Transit', 'time': '5 hours ago'},
            {'crop': 'Potatoes', 'qty': '30 MT', 'status': 'Pledged', 'time': '1 day ago'},
          ];
          final t = transactions[index];
          return ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFD7EBDD), child: Icon(Icons.agriculture, color: Color(0xFF0F7D3A))),
            title: Text(t['crop']!, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${t['qty']} • ${t['time']}'),
            trailing: Chip(
              label: Text(t['status']!, style: const TextStyle(fontSize: 10, color: Colors.white)),
              backgroundColor: t['status'] == 'Delivered' ? Colors.green : (t['status'] == 'In Transit' ? Colors.blue : Colors.orange),
            ),
          );
        },
      ),
    );
  }
}
