import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kissan/features/authentication/presentation/providers/auth_provider.dart';
import '../models/delivery_request_model.dart';
import '../viewmodel/logistics_marketplace_viewmodel.dart';

class SubmitOfferDialog extends StatefulWidget {
  final DeliveryRequestModel request;

  const SubmitOfferDialog({super.key, required this.request});

  @override
  State<SubmitOfferDialog> createState() => _SubmitOfferDialogState();
}

class _SubmitOfferDialogState extends State<SubmitOfferDialog> {
  final _formKey = GlobalKey<FormState>();
  final _priceCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _priceCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitOffer(LogisticsMarketplaceViewModel vm, AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final transporterName = auth.appUser?.fullName ?? 'Logistics Partner';
    final transporterPhone = auth.appUser?.phoneNumber ?? '';
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0.0;

    final success = await vm.submitOffer(
      requestId: widget.request.id,
      offeredPrice: price,
      message: _messageCtrl.text.trim(),
      transporterName: transporterName,
      transporterPhone: transporterPhone,
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Offer submitted successfully! The farmer will review your offer.'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(vm.errorMessage ?? 'Failed to submit offer.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LogisticsMarketplaceViewModel>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Offer for ${widget.request.title}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Text(
                'Farmer proposed price: NPR ${widget.request.offerPrice.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Your Proposed Price (NPR)',
                  hintText: 'Enter your offer price',
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  prefixIcon: const Icon(Icons.payments, color: Color(0xFF0F7D3A)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter an offer price';
                  if ((double.tryParse(val.trim()) ?? 0) <= 0) return 'Invalid price';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _messageCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Optional Message',
                  hintText: 'e.g. Can load at 2 PM with refrigerated truck',
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  prefixIcon: const Icon(Icons.message, color: Color(0xFF0F7D3A)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : () => _submitOffer(vm, auth),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F7D3A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Submit Offer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
