import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kissan/features/authentication/presentation/providers/auth_provider.dart';
import '../models/logistics_offer_model.dart';
import '../models/logistics_negotiation_model.dart';
import '../viewmodel/logistics_marketplace_viewmodel.dart';

class LogisticsNegotiationScreen extends StatefulWidget {
  final LogisticsOfferModel offer;

  const LogisticsNegotiationScreen({super.key, required this.offer});

  @override
  State<LogisticsNegotiationScreen> createState() => _LogisticsNegotiationScreenState();
}

class _LogisticsNegotiationScreenState extends State<LogisticsNegotiationScreen> {
  final _priceCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _priceCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitCounter(LogisticsMarketplaceViewModel vm, AuthProvider auth) async {
    final priceStr = _priceCtrl.text.trim();
    if (priceStr.isEmpty || (double.tryParse(priceStr) ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid counter price.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final uid = auth.appUser?.uid ?? auth.firebaseUser?.uid ?? '';
    final role = auth.appUser?.role?.name ?? 'transporter';
    final name = auth.appUser?.fullName ?? 'User';

    final counter = LogisticsNegotiationModel(
      id: '',
      requestId: widget.offer.requestId,
      offerId: widget.offer.id,
      senderUid: uid,
      senderRole: role,
      senderName: name,
      proposedPrice: double.parse(priceStr),
      message: _msgCtrl.text.trim(),
      status: 'pending',
    );

    final success = await vm.submitCounterOffer(counter);

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        _priceCtrl.clear();
        _msgCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Counter offer sent!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LogisticsMarketplaceViewModel>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: Text(
          'Negotiation - ${widget.offer.transporterName}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
        ),
        backgroundColor: const Color(0xFF0F7D3A),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Offer Header Card
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Original Offered Price', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                    Text('NPR ${widget.offer.offeredPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F7D3A))),
                  ],
                ),
                if (widget.offer.message != null && widget.offer.message!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Note: "${widget.offer.message}"', style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF64748B))),
                ],
              ],
            ),
          ),
          const Divider(height: 1),

          // Negotiation History Stream
          Expanded(
            child: StreamBuilder<List<LogisticsNegotiationModel>>(
              stream: vm.streamNegotiations(widget.offer.id),
              builder: (context, snapshot) {
                final history = snapshot.data ?? [];
                if (history.isEmpty) {
                  return const Center(
                    child: Text('No counter-offers yet. Enter a price below to counter.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];
                    final isMe = item.senderUid == (auth.appUser?.uid ?? auth.firebaseUser?.uid);

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? const Color(0xFFE8F5E9) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.senderName} (${item.senderRole})',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Counter Price: NPR ${item.proposedPrice.toStringAsFixed(0)}',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                            ),
                            if (item.message != null && item.message!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(item.message!, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Submit Counter Input & Action Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'New Counter Price (NPR)',
                          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : () => _submitCounter(vm, auth),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F7D3A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Counter'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final success = await vm.rejectOffer(
                            offerId: widget.offer.id,
                            requestId: widget.offer.requestId,
                          );
                          if (context.mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Negotiation rejected.'), backgroundColor: Colors.redAccent),
                            );
                            Navigator.pop(context);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Reject Deal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final lastPrice = double.tryParse(_priceCtrl.text.trim()) ?? widget.offer.offeredPrice;
                          final success = await vm.directAcceptRequest(
                            requestId: widget.offer.requestId,
                            transporterName: widget.offer.transporterName,
                            agreedPrice: lastPrice,
                          );
                          if (context.mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Deal agreed & confirmed!'), backgroundColor: Color(0xFF10B981)),
                            );
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F7D3A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Confirm Deal'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
