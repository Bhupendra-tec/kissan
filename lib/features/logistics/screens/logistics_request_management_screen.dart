import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kissan/features/authentication/presentation/providers/auth_provider.dart';
import '../viewmodel/logistics_marketplace_viewmodel.dart';
import 'logistics_request_details_screen.dart';
import 'submit_offer_dialog.dart';

class LogisticsRequestManagementScreen extends StatefulWidget {
  const LogisticsRequestManagementScreen({super.key});

  @override
  State<LogisticsRequestManagementScreen> createState() => _LogisticsRequestManagementScreenState();
}

class _LogisticsRequestManagementScreenState extends State<LogisticsRequestManagementScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final uid = auth.appUser?.uid ?? auth.firebaseUser?.uid;
      if (uid != null) {
        Provider.of<LogisticsMarketplaceViewModel>(context, listen: false).initialize(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LogisticsMarketplaceViewModel>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text(
          'Logistics Request Management',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F7D3A),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Tab Switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _buildTabChip(0, 'Incoming Requests (${vm.availableRequestsCount})'),
                const SizedBox(width: 8),
                _buildTabChip(1, 'My Offers (${vm.submittedOffersCount})'),
                const SizedBox(width: 8),
                _buildTabChip(2, 'Confirmed Bookings (${vm.confirmedDeliveriesCount})'),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: IndexedStack(
              index: _tabIndex,
              children: [
                _buildIncomingRequestsSection(vm),
                _buildMyOffersSection(vm),
                _buildConfirmedBookingsSection(vm),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabChip(int index, String label) {
    final isSelected = _tabIndex == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _tabIndex = index);
      },
      selectedColor: const Color(0xFF0F7D3A),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF1E293B),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
    );
  }

  Widget _buildIncomingRequestsSection(LogisticsMarketplaceViewModel vm) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF0F7D3A)));
    }

    if (vm.incomingRequests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.local_shipping_outlined, size: 48, color: Color(0xFF94A3B8)),
              SizedBox(height: 12),
              Text(
                'No incoming transportation requests available at the moment.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.incomingRequests.length,
      itemBuilder: (context, index) {
        final request = vm.incomingRequests[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(request.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('NPR ${request.offerPrice.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F7D3A))),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Farmer: ${request.farmerName} • Qty: ${request.quantity} ${request.unit}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 10),
                Text('Pickup: ${request.pickupLocation}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                Text('Destination: ${request.destinationLocation}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChangeNotifierProvider.value(
                              value: vm,
                              child: LogisticsRequestDetailsScreen(request: request),
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F7D3A),
                        side: const BorderSide(color: Color(0xFF0F7D3A)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('View Details'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => ChangeNotifierProvider.value(
                            value: vm,
                            child: SubmitOfferDialog(request: request),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F7D3A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Submit Offer'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMyOffersSection(LogisticsMarketplaceViewModel vm) {
    if (vm.submittedOffers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.gavel, size: 48, color: Color(0xFF94A3B8)),
              SizedBox(height: 12),
              Text('No submitted offers yet.', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.submittedOffers.length,
      itemBuilder: (context, index) {
        final offer = vm.submittedOffers[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text('Offered Price: NPR ${offer.offeredPrice.toStringAsFixed(0)}'),
            subtitle: Text('Status: ${offer.status.toUpperCase()}'),
            trailing: Chip(
              label: Text(offer.status, style: const TextStyle(fontSize: 10, color: Colors.white)),
              backgroundColor: offer.status == 'accepted' ? Colors.green : Colors.orange,
            ),
          ),
        );
      },
    );
  }

  Widget _buildConfirmedBookingsSection(LogisticsMarketplaceViewModel vm) {
    if (vm.bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.assignment_turned_in, size: 48, color: Color(0xFF94A3B8)),
              SizedBox(height: 12),
              Text('No confirmed bookings yet.', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.bookings.length,
      itemBuilder: (context, index) {
        final booking = vm.bookings[index];
        final isDone = booking.status == 'done' || booking.status == 'completed';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      booking.commodity,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDone
                            ? const Color(0xFF10B981).withValues(alpha: 0.1)
                            : const Color(0xFF0F7D3A).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isDone ? 'DONE' : 'CONFIRMED',
                        style: TextStyle(
                          color: isDone ? const Color(0xFF10B981) : const Color(0xFF0F7D3A),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Farmer: ${booking.farmerName} • Qty: ${booking.quantity} ${booking.unit}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8),
                Text(
                  'Route: ${booking.pickupLocation} → ${booking.destinationLocation}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Agreed Rate: NPR ${booking.agreedPrice.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F7D3A)),
                    ),
                    if (!isDone)
                      ElevatedButton.icon(
                        onPressed: () async {
                          final success = await vm.markDeliveryAsDone(booking.requestId);
                          if (context.mounted) {
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Delivery marked as Done! Synced with Farmer Dashboard.'),
                                  backgroundColor: Color(0xFF10B981),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(vm.errorMessage ?? 'Failed to update status.'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.check_circle_outline, size: 16),
                        label: const Text('Mark as Done'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F7D3A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle, size: 14, color: Color(0xFF10B981)),
                            SizedBox(width: 4),
                            Text('Completed', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
