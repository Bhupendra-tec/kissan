import 'package:flutter/material.dart';

class WholesaleManagementScreen extends StatelessWidget {
  const WholesaleManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text(
          'Wholesale Management',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F7D3A),
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              isScrollable: true,
              labelColor: Color(0xFF0F7D3A),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Color(0xFF0F7D3A),
              tabs: [
                Tab(text: 'Lifecycle (US-53)'),
                Tab(text: 'Archive & Audit (US-54)'),
                Tab(text: 'Preferred Suppliers (US-55)'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildLifecycleDashboard(),
                  _buildArchive(),
                  _buildSupplierHub(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLifecycleDashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Trade Lifecycle',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _buildLifecycleStep(
          'Pledged (3 Lots)',
          'Waiting for dispatch from farm.',
          Icons.handshake,
          Colors.orange,
        ),
        _buildLifecycleStep(
          'In Transit (1 Lot)',
          'Driver en route to Kalimati Mandi.',
          Icons.local_shipping,
          Colors.blue,
        ),
        _buildLifecycleStep(
          'Warehouse Intake (2 Lots)',
          'Weighbridge processing pending.',
          Icons.warehouse,
          Colors.purple,
        ),
        _buildLifecycleStep(
          'Settlement',
          'Payments pending for completed intakes.',
          Icons.account_balance,
          Colors.green,
        ),
      ],
    );
  }

  Widget _buildLifecycleStep(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }

  Widget _buildArchive() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search past transactions...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.filter_list, color: Color(0xFF0F7D3A)),
                onPressed: () {},
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: 3,
            itemBuilder: (context, index) {
              return const Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  title: Text('Txn #9021 - Potatoes (50 MT)'),
                  subtitle: Text(
                    'Date: 12 Sep 2023 • Supplier: Ramesh\nSettled Amount: Rs. 1,500,000',
                  ),
                  isThreeLine: true,
                  trailing: Icon(
                    Icons.download,
                    color: Color(0xFF0F7D3A),
                  ), // CSV/PDF export UI
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSupplierHub() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Shortlisted Cooperatives',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Add Folder'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.star, color: Colors.amber),
            ),
            title: const Text('Dhading Cooperative (Tier 1)'),
            subtitle: const Text('Note: Highly reliable for Tomatoes.'),
            trailing: IconButton(
              icon: const Icon(Icons.edit_note),
              onPressed: () {},
            ),
            onTap: () {},
          ),
        ),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.star, color: Colors.amber),
            ),
            title: const Text('Kavre Suppliers'),
            subtitle: const Text('Note: Best for Maize & Rice.'),
            trailing: IconButton(
              icon: const Icon(Icons.edit_note),
              onPressed: () {},
            ),
            onTap: () {},
          ),
        ),
      ],
    );
  }
}
