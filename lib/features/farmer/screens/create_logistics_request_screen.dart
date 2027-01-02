import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kissan/features/authentication/presentation/providers/auth_provider.dart';
import 'package:kissan/features/logistics/models/delivery_request_model.dart';
import '../viewmodel/farmer_logistics_viewmodel.dart';

class CreateLogisticsRequestScreen extends StatefulWidget {
  const CreateLogisticsRequestScreen({super.key});

  @override
  State<CreateLogisticsRequestScreen> createState() => _CreateLogisticsRequestScreenState();
}

class _CreateLogisticsRequestScreenState extends State<CreateLogisticsRequestScreen> {
  final _formKey = GlobalKey<FormState>();

  final _productNameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _pickupLocationCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();

  String _selectedUnit = 'tonne';
  bool _isSubmitting = false;

  final List<String> _units = ['tonne', 'kg', 'quintal', 'crate'];

  @override
  void dispose() {
    _productNameCtrl.dispose();
    _quantityCtrl.dispose();
    _pickupLocationCtrl.dispose();
    _destinationCtrl.dispose();
    _priceCtrl.dispose();
    _dateCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }

  void _selectPickupDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _dateCtrl.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  void _useCurrentGpsLocation() {
    setState(() {
      _pickupLocationCtrl.text = 'Current GPS Location (Chitwan Agri Zone)';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('GPS coordinates captured for pickup location.'),
        backgroundColor: Color(0xFF0F7D3A),
      ),
    );
  }

  Future<void> _submitForm(FarmerLogisticsViewModel vm, AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final farmerUid = auth.appUser?.uid ?? auth.firebaseUser?.uid ?? '';
    final farmerName = auth.appUser?.fullName ?? 'Farmer';

    final newRequest = DeliveryRequestModel(
      id: '',
      requesterUid: farmerUid,
      farmerName: farmerName,
      title: _productNameCtrl.text.trim(),
      quantity: double.tryParse(_quantityCtrl.text.trim()) ?? 1.0,
      unit: _selectedUnit,
      pickupLocation: _pickupLocationCtrl.text.trim(),
      destinationLocation: _destinationCtrl.text.trim(),
      pickupLat: 27.68,
      pickupLng: 84.43,
      destLat: 27.71,
      destLng: 85.32,
      distanceKm: 98.0,
      offerPrice: double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
      priceLabel: 'Proposed Price',
      pickupDate: _dateCtrl.text.trim().isNotEmpty ? _dateCtrl.text.trim() : 'Today',
      instructions: _instructionsCtrl.text.trim(),
      status: 'pending',
    );

    final success = await vm.createRequest(newRequest);

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transportation request created and broadcasted to logistics providers!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(vm.errorMessage ?? 'Failed to submit request.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FarmerLogisticsViewModel>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text(
          'Create Logistics Request',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F7D3A),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Product & Cargo Information',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _productNameCtrl,
                decoration: _inputDecoration('Product Name', 'Enter product name', Icons.eco),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter product name' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('Quantity', 'Enter quantity', Icons.scale),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Enter quantity';
                        if ((double.tryParse(val.trim()) ?? 0) <= 0) return 'Invalid quantity';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedUnit,
                      decoration: _inputDecoration('Unit', 'Unit', Icons.unfold_more),
                      items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedUnit = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Route & Locations',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pickupLocationCtrl,
                decoration: _inputDecoration('Pickup Location', 'Select pickup location', Icons.trip_origin).copyWith(
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.my_location, color: Color(0xFF0F7D3A)),
                    onPressed: _useCurrentGpsLocation,
                  ),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter pickup location' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _destinationCtrl,
                decoration: _inputDecoration('Destination', 'Enter delivery destination', Icons.place),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter destination' : null,
              ),
              const SizedBox(height: 20),
              const Text(
                'Pricing & Schedule',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Proposed Price (NPR)', 'Enter your proposed transportation price', Icons.payments),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter initial price';
                  if ((double.tryParse(val.trim()) ?? 0) <= 0) return 'Invalid price';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: _selectPickupDate,
                decoration: _inputDecoration('Required Pickup Date', 'Select pickup date', Icons.calendar_month),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _instructionsCtrl,
                maxLines: 2,
                decoration: _inputDecoration('Additional Instructions', 'Add any special transportation requirements', Icons.notes),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : () => _submitForm(vm, auth),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F7D3A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Submit Request', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF0F7D3A), size: 20),
      fillColor: Colors.white,
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0F7D3A), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
