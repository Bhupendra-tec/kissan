import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/delivery_request_model.dart';
import '../viewmodel/logistics_marketplace_viewmodel.dart';
import 'submit_offer_dialog.dart';

class LogisticsRequestDetailsScreen extends StatelessWidget {
  final DeliveryRequestModel request;

  const LogisticsRequestDetailsScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LogisticsMarketplaceViewModel>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: Text(
          request.title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F7D3A),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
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
                          request.title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            request.status.toUpperCase(),
                            style: const TextStyle(color: Color(0xFF0F7D3A), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Farmer: ${request.farmerName}',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(Icons.scale, 'Quantity & Cargo', '${request.quantity} ${request.unit} (${request.meta ?? "Standard Load"})'),
                    const SizedBox(height: 10),
                    _buildDetailRow(Icons.trip_origin, 'Pickup Location', request.pickupLocation),
                    const SizedBox(height: 10),
                    _buildDetailRow(Icons.place, 'Delivery Destination', request.destinationLocation),
                    const SizedBox(height: 10),
                    _buildDetailRow(Icons.route, 'Estimated Distance', '${request.distanceKm.toStringAsFixed(0)} km'),
                    const SizedBox(height: 10),
                    _buildDetailRow(Icons.calendar_month, 'Pickup Date', request.pickupDate ?? 'Today'),
                    const SizedBox(height: 10),
                    _buildDetailRow(Icons.payments, 'Farmer Proposed Price', 'NPR ${request.offerPrice.toStringAsFixed(0)}'),
                    if (request.instructions != null && request.instructions!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildDetailRow(Icons.notes, 'Special Instructions', request.instructions!),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final success = await vm.directAcceptRequest(
                        requestId: request.id,
                        transporterName: 'Logistics Partner',
                        agreedPrice: request.offerPrice,
                      );
                      if (context.mounted && success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Accepted request for NPR ${request.offerPrice.toStringAsFixed(0)}!'),
                            backgroundColor: const Color(0xFF10B981),
                          ),
                        );
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Accept Proposed Price'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0F7D3A),
                      side: const BorderSide(color: Color(0xFF0F7D3A)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await showDialog(
                        context: context,
                        builder: (_) => ChangeNotifierProvider.value(
                          value: vm,
                          child: SubmitOfferDialog(request: request),
                        ),
                      );
                    },
                    icon: const Icon(Icons.gavel, size: 18),
                    label: const Text('Counter-Offer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F7D3A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF0F7D3A)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
            ],
          ),
        ),
      ],
    );
  }
}
