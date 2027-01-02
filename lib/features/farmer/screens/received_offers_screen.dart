import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kissan/features/logistics/models/delivery_request_model.dart';
import 'package:kissan/features/logistics/models/logistics_offer_model.dart';
import '../viewmodel/farmer_logistics_viewmodel.dart';

class ReceivedOffersScreen extends StatelessWidget {
  final DeliveryRequestModel request;

  const ReceivedOffersScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FarmerLogisticsViewModel>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: Text(
          'Offers for ${request.title}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
        ),
        backgroundColor: const Color(0xFF0F7D3A),
        elevation: 0,
      ),
      body: StreamBuilder<List<LogisticsOfferModel>>(
        stream: vm.streamOffers(request.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF0F7D3A)),
            );
          }

          final offers = snapshot.data ?? [];

          if (offers.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.local_shipping_outlined, size: 48, color: Color(0xFF94A3B8)),
                    SizedBox(height: 12),
                    Text(
                      'No offers received yet',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Logistics providers nearby are reviewing your request. Offers will appear here in real time.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              final isAccepted = offer.status == 'accepted';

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
                          Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFE8F5E9),
                                child: Icon(Icons.person, color: Color(0xFF0F7D3A)),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    offer.transporterName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star, size: 14, color: Colors.amber),
                                      const SizedBox(width: 2),
                                      Text('${offer.transporterRating}', style: const TextStyle(fontSize: 11)),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Text(
                            'NPR ${offer.offeredPrice.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F7D3A)),
                          ),
                        ],
                      ),
                      if (offer.message != null && offer.message!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Note: "${offer.message}"',
                          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Distance: ${offer.distanceKm.toStringAsFixed(0)} km',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                          Row(
                            children: [
                              if (offer.status == 'rejected')
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFFCA5A5)),
                                  ),
                                  child: const Text('Rejected', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                                )
                              else ...[
                                OutlinedButton(
                                  onPressed: isAccepted
                                      ? null
                                      : () async {
                                          final success = await vm.rejectTransporterOffer(
                                            offerId: offer.id,
                                            requestId: request.id,
                                          );
                                          if (context.mounted && success) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Offer rejected.'),
                                                backgroundColor: Colors.redAccent,
                                              ),
                                            );
                                          }
                                        },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.redAccent,
                                    side: const BorderSide(color: Colors.redAccent),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: const Text('Reject'),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: isAccepted
                                      ? null
                                      : () async {
                                          final success = await vm.acceptTransporterOffer(
                                            requestId: request.id,
                                            offerId: offer.id,
                                            transporterUid: offer.transporterUid,
                                            transporterName: offer.transporterName,
                                            agreedPrice: offer.offeredPrice,
                                          );

                                          if (context.mounted) {
                                            if (success) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Offer accepted! ${offer.transporterName} assigned to delivery.'),
                                                  backgroundColor: const Color(0xFF10B981),
                                                ),
                                              );
                                              Navigator.pop(context);
                                            } else {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(vm.errorMessage ?? 'Failed to accept offer.'),
                                                  backgroundColor: Colors.redAccent,
                                                ),
                                              );
                                            }
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isAccepted ? Colors.grey : const Color(0xFF0F7D3A),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text(isAccepted ? 'Accepted' : 'Accept & Assign'),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
