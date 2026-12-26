import 'package:flutter/material.dart';

class WholesaleTradingScreen extends StatefulWidget {
  const WholesaleTradingScreen({super.key});

  @override
  State<WholesaleTradingScreen> createState() => _WholesaleTradingScreenState();
}

class _WholesaleTradingScreenState extends State<WholesaleTradingScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text(
          'Wholesale Trading & RFQ',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F7D3A),
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: IndexedStack(
              index: _tabIndex,
              children: [
                _buildCropListings(),
                _buildRFQs(),
                _buildAllocations(),
                _buildMessaging(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          _buildTab(0, 'Catalog (US-45)'),
          const SizedBox(width: 8),
          _buildTab(1, 'RFQs (US-46)'),
          const SizedBox(width: 8),
          _buildTab(2, 'Demand & Allocation (US-47)'),
          const SizedBox(width: 8),
          _buildTab(3, 'Messaging (US-49)'),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String title) {
    final isSelected = _tabIndex == index;
    return ChoiceChip(
      label: Text(title),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _tabIndex = index);
      },
      selectedColor: const Color(0xFF0F7D3A),
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
    );
  }

  Widget _buildCropListings() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Premium Red Tomatoes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Grade A',
                        style: TextStyle(color: Colors.green, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Supplier: Chitwan Farmers Coop'),
                const Text('Available Volume: 45 MT'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F7D3A),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Initiate Purchase'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRFQs() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ElevatedButton.icon(
          onPressed: () {
            // US-48 Implementation part (Target Price & Budget) can be part of this creation modal.
            _showCreateRFQModal(context);
          },
          icon: const Icon(Icons.add),
          label: const Text('Create New RFQ (US-46 & US-48)'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F7D3A),
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Active RFQs',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            title: const Text('Need 100 MT Potato'),
            subtitle: const Text(
              'Deadline: 20 Oct • Target Price: Rs.45/kg (±5%)',
            ),
            trailing: const Chip(
              label: Text('3 Bids'),
              backgroundColor: Colors.amberAccent,
            ),
            onTap: () {},
          ),
        ),
      ],
    );
  }

  void _showCreateRFQModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create RFQ & Target Budget',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const TextField(
              decoration: InputDecoration(labelText: 'Commodity (e.g. Rice)'),
            ),
            const TextField(
              decoration: InputDecoration(labelText: 'Quantity (MT)'),
            ),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Target Price per Kg (Rs.)',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F7D3A),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Publish RFQ'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAllocations() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Staged Allocations for "100 MT Potato"',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: 0.6,
          backgroundColor: Colors.grey.shade300,
          color: const Color(0xFF0F7D3A),
        ),
        const SizedBox(height: 8),
        const Text('60 MT Committed out of 100 MT Target'),
        const SizedBox(height: 16),
        const Card(
          child: ListTile(
            title: Text('Lot 1: 30 MT (Supplier: Ramesh)'),
            subtitle: Text('Status: Confirmed'),
            trailing: Icon(Icons.check_circle, color: Colors.green),
          ),
        ),
        const Card(
          child: ListTile(
            title: Text('Lot 2: 30 MT (Supplier: Sita)'),
            subtitle: Text('Status: Pending Acceptance'),
            trailing: Icon(Icons.access_time, color: Colors.orange),
          ),
        ),
      ],
    );
  }

  Widget _buildMessaging() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: const Text('Kavre Cooperative'),
            subtitle: const Text(
              'Are you willing to accept 40 MT instead of 50 MT?',
            ),
            trailing: const Text('10:30 AM', style: TextStyle(fontSize: 12)),
            onTap: () {},
          ),
        );
      },
    );
  }
}
