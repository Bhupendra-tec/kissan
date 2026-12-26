import 'package:flutter/material.dart';

class PriceNegotiationScreen extends StatefulWidget {
  const PriceNegotiationScreen({super.key});

  @override
  State<PriceNegotiationScreen> createState() => _PriceNegotiationScreenState();
}

class _PriceNegotiationScreenState extends State<PriceNegotiationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text(
          'Price Negotiation',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F7D3A),
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              labelColor: Color(0xFF0F7D3A),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Color(0xFF0F7D3A),
              tabs: [
                Tab(text: 'Counter Offers (US-50 & 51)'),
                Tab(text: 'Forward Contracts (US-52)'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [_buildCounterOffers(), _buildForwardContracts()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterOffers() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Offer: 20 MT Onion',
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
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Expires: 12h',
                        style: TextStyle(color: Colors.orange, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Supplier: Hari Bahadur'),
                const Text('Proposed Price: Rs.60 / kg'),
                const Text('Your Target: Rs.55 / kg'),
                const Divider(height: 24),
                const Text(
                  'Total Payout at Proposed: Rs.1,200,000',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // US-51: Volume & Allocation Counter Proposals
                          _showCounterProposalDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black87,
                        ),
                        child: const Text('Counter'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F7D3A),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Accept'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCounterProposalDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Make a Counter Proposal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              TextField(
                decoration: InputDecoration(labelText: 'New Price (Rs/kg)'),
              ),
              SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(labelText: 'Adjust Quantity (MT)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F7D3A),
                foregroundColor: Colors.white,
              ),
              child: const Text('Send Counter'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildForwardContracts() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Pre-Harvest Forward Contracts (US-52)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            title: const Text('Contract #FWD-102'),
            subtitle: const Text(
              'Supplier: Dhading Co-op\nCrop: Maize (50 MT)\nEstimated Harvest: 15 Nov\nAdvance Paid: Rs.150,000',
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {},
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.handshake),
          label: const Text('Draft New Pre-Harvest Contract'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F7D3A),
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
