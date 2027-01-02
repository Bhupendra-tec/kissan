import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kissan/features/authentication/presentation/providers/auth_provider.dart';
import 'package:kissan/features/logistics/models/delivery_request_model.dart';
import '../viewmodel/farmer_logistics_viewmodel.dart';
import 'create_logistics_request_screen.dart';
import 'received_offers_screen.dart';

class FarmerLogisticsManagementScreen extends StatefulWidget {
  const FarmerLogisticsManagementScreen({super.key});

  @override
  State<FarmerLogisticsManagementScreen> createState() => _FarmerLogisticsManagementScreenState();
}

class _FarmerLogisticsManagementScreenState extends State<FarmerLogisticsManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final uid = auth.appUser?.uid ?? auth.firebaseUser?.uid;
      if (uid != null) {
        Provider.of<FarmerLogisticsViewModel>(context, listen: false).initialize(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FarmerLogisticsViewModel>(context);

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
          // Section A: Create Request Header Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Transportation Requests',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    Text(
                      'Arrange trucks & pick-ups for harvest',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(
                          value: vm,
                          child: const CreateLogisticsRequestScreen(),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New Request'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F7D3A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Section B: Requests List
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF0F7D3A)))
                : vm.requests.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.local_shipping_outlined, size: 48, color: Color(0xFF94A3B8)),
                              SizedBox(height: 12),
                              Text(
                                'No transportation requests yet',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Tap "New Request" above to arrange transportation for your agricultural products.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: vm.requests.length,
                        itemBuilder: (context, index) {
                          final request = vm.requests[index];
                          return _buildRequestCard(context, vm, request);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, FarmerLogisticsViewModel vm, DeliveryRequestModel request) {
    final isDone = request.status == 'done' || request.status == 'completed';
    final isConfirmed = (request.status == 'confirmed' ||
            request.status == 'assigned' ||
            request.status == 'in_transit') &&
        !isDone;

    final statusColor = isDone
        ? const Color(0xFF059669)
        : (isConfirmed
            ? const Color(0xFF10B981)
            : (request.status == 'receiving_offers' ? Colors.orange : const Color(0xFF2563EB)));

    final statusText = isDone ? 'DONE' : (isConfirmed ? 'CONFIRMED' : request.status.toUpperCase());

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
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
                Expanded(
                  child: Text(
                    request.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Quantity: ${request.quantity} ${request.unit} • Rate: NPR ${request.offerPrice.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.trip_origin, size: 14, color: Color(0xFF0F7D3A)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(request.pickupLocation, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(left: 6),
              child: SizedBox(height: 8, child: VerticalDivider(color: Color(0xFFE2E8F0), thickness: 1.5)),
            ),
            Row(
              children: [
                const Icon(Icons.place, size: 14, color: Colors.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(request.destinationLocation, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            if (isDone) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.task_alt, color: Color(0xFF059669), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Delivery Completed (${request.transporterName ?? "Logistics Partner"})',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF065F46)),
                          ),
                          const Text(
                            'Goods delivered from farmer to wholesaler • Marked as Done',
                            style: TextStyle(fontSize: 11, color: Color(0xFF047857)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (isConfirmed) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Confirmed Partner: ${request.transporterName ?? "Logistics Partner"}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F7D3A)),
                          ),
                          Text(
                            'Agreed Price: NPR ${request.offerPrice.toStringAsFixed(0)} • Booking Active',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF047857)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${request.offersCount} Offers Received',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F7D3A)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider.value(
                            value: vm,
                            child: ReceivedOffersScreen(request: request),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8F5E9),
                      foregroundColor: const Color(0xFF0F7D3A),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('View Offers'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
