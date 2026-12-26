import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/warehouse_viewmodel.dart';
import '../model/warehouse_model.dart';

class AddWarehouseScreen extends StatefulWidget {
  final WarehouseModel? warehouseToEdit;

  const AddWarehouseScreen({super.key, this.warehouseToEdit});

  @override
  State<AddWarehouseScreen> createState() => _AddWarehouseScreenState();
}

class _AddWarehouseScreenState extends State<AddWarehouseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _provinceCtrl;
  late final TextEditingController _districtCtrl;
  late final TextEditingController _municipalityCtrl;
  late final TextEditingController _wardCtrl;
  late final TextEditingController _capacityCtrl;
  
  String _storageType = 'General Storage';
  bool _isSaving = false;

  final List<String> _storageTypes = ['General Storage', 'Cold Storage', 'Grain Silo', 'Bonded Warehouse'];

  @override
  void initState() {
    super.initState();
    final w = widget.warehouseToEdit;
    _nameCtrl = TextEditingController(text: w?.name ?? '');
    _addressCtrl = TextEditingController(text: w?.address ?? '');
    _provinceCtrl = TextEditingController(text: w?.province ?? '');
    _districtCtrl = TextEditingController(text: w?.district ?? '');
    _municipalityCtrl = TextEditingController(text: w?.municipality ?? '');
    _wardCtrl = TextEditingController(text: w?.ward ?? '');
    _capacityCtrl = TextEditingController(text: w != null ? '${w.totalCapacityTonnes}' : '');
    if (w != null && _storageTypes.contains(w.storageType)) {
      _storageType = w.storageType;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _provinceCtrl.dispose();
    _districtCtrl.dispose();
    _municipalityCtrl.dispose();
    _wardCtrl.dispose();
    _capacityCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveWarehouse() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final viewModel = Provider.of<WarehouseViewModel>(context, listen: false);
    final capacity = double.tryParse(_capacityCtrl.text.trim()) ?? 0.0;

    bool success = false;
    if (widget.warehouseToEdit == null) {
      success = await viewModel.createWarehouse(
        name: _nameCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        province: _provinceCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        municipality: _municipalityCtrl.text.trim(),
        ward: _wardCtrl.text.trim(),
        totalCapacityTonnes: capacity,
        storageType: _storageType,
      );
    } else {
      final updated = widget.warehouseToEdit!.copyWith(
        name: _nameCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        province: _provinceCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        municipality: _municipalityCtrl.text.trim(),
        ward: _wardCtrl.text.trim(),
        totalCapacityTonnes: capacity,
        storageType: _storageType,
      );
      success = await viewModel.updateWarehouse(updated);
    }

    setState(() => _isSaving = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.warehouseToEdit == null ? 'Warehouse added successfully!' : 'Warehouse updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.errorMessage ?? 'Failed to save warehouse'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.warehouseToEdit != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Warehouse' : 'Add New Warehouse', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
              const Text('Warehouse Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 12),
              _buildTextField('Warehouse / Depot Name', _nameCtrl, Icons.warehouse),
              _buildTextField('Street Address', _addressCtrl, Icons.location_on),
              Row(
                children: [
                  Expanded(child: _buildTextField('Province', _provinceCtrl, Icons.map)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTextField('District', _districtCtrl, Icons.domain)),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _buildTextField('Municipality', _municipalityCtrl, Icons.account_balance)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTextField('Ward Number', _wardCtrl, Icons.home, keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Capacity & Storage Type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 12),
              _buildTextField('Total Capacity (Tonnes)', _capacityCtrl, Icons.square_foot, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _storageType,
                decoration: InputDecoration(
                  labelText: 'Storage Type',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                ),
                items: _storageTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _storageType = val);
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveWarehouse,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F7D3A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isEditing ? 'Update Warehouse' : 'Save Warehouse', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: (value) => value == null || value.trim().isEmpty ? 'Please enter $label' : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF0F7D3A)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
        ),
      ),
    );
  }
}
