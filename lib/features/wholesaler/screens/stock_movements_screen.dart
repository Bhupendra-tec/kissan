import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/warehouse_model.dart';
import '../viewmodel/warehouse_viewmodel.dart';

class StockMovementsScreen extends StatefulWidget {
  final WarehouseModel warehouse;

  const StockMovementsScreen({super.key, required this.warehouse});

  @override
  State<StockMovementsScreen> createState() => _StockMovementsScreenState();
}

class _StockMovementsScreenState extends State<StockMovementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WarehouseViewModel>(context, listen: false).selectWarehouse(widget.warehouse.warehouseId);
    });
  }

  void _showRecordMovementDialog(BuildContext context, WarehouseViewModel viewModel) {
    final productCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    String movementType = 'received'; // 'received' or 'dispatched'

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Record Stock Movement'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: movementType,
                      decoration: InputDecoration(
                        labelText: 'Movement Type',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'received', child: Text('Incoming Stock (Received)')),
                        DropdownMenuItem(value: 'dispatched', child: Text('Outgoing Stock (Dispatched)')),
                      ],
                      onChanged: (val) {
                        if (val != null) setStateDialog(() => movementType = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: productCtrl,
                      decoration: InputDecoration(
                        labelText: 'Product / Commodity (e.g. Basmati Rice)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Quantity in Tonnes',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F7D3A), foregroundColor: Colors.white),
                  onPressed: () async {
                    final product = productCtrl.text.trim();
                    final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;

                    if (product.isEmpty || qty <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter valid product and quantity')),
                      );
                      return;
                    }

                    Navigator.pop(context);
                    final success = await viewModel.recordStockMovement(
                      warehouseId: widget.warehouse.warehouseId,
                      product: product,
                      quantityTonnes: qty,
                      movementType: movementType,
                      recordedBy: 'Wholesaler Admin',
                    );

                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? 'Stock movement recorded as pending.' : 'Failed to record movement'),
                        backgroundColor: success ? Colors.green : Colors.redAccent,
                      ),
                    );
                  },
                  child: const Text('Record'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<WarehouseViewModel>(context);
    final currentWarehouse = viewModel.warehouses.firstWhere(
      (w) => w.warehouseId == widget.warehouse.warehouseId,
      orElse: () => widget.warehouse,
    );

    // Show all stock movements; pending show 'Confirm' button, confirmed show non-interactive 'Done' badge
    final movements = viewModel.stockMovements;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: Text('Stock: ${widget.warehouse.name}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0F7D3A),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: () => _showRecordMovementDialog(context, viewModel),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMiniMetric('Total', '${currentWarehouse.totalCapacityTonnes} T', Colors.blue),
                _buildMiniMetric('Occupied', '${currentWarehouse.occupiedCapacityTonnes} T', Colors.orange),
                _buildMiniMetric('Available', '${currentWarehouse.availableCapacityTonnes} T', Colors.green),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: movements.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey),
                        const SizedBox(height: 10),
                        const Text('No stock movements recorded yet.', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F7D3A), foregroundColor: Colors.white),
                          onPressed: () => _showRecordMovementDialog(context, viewModel),
                          child: const Text('Record New Movement'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: movements.length,
                    itemBuilder: (context, index) {
                      final movement = movements[index];
                      final isReceived = movement.movementType == 'received';
                      final isConfirmed = movement.status == 'confirmed';

                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: CircleAvatar(
                            backgroundColor: isReceived ? Colors.green.shade50 : Colors.orange.shade50,
                            child: Icon(
                              isReceived ? Icons.arrow_downward : Icons.arrow_upward,
                              color: isReceived ? Colors.green : Colors.orange,
                            ),
                          ),
                          title: Text(
                            '${isReceived ? 'Received' : 'Dispatched'}: ${movement.product}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('Quantity: ${movement.quantityTonnes} Tonnes', style: const TextStyle(fontWeight: FontWeight.w600)),
                              Text('Status: ${movement.status.toUpperCase()} • By: ${movement.recordedBy}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                            ],
                          ),
                          trailing: isConfirmed
                              ? const Chip(
                                  label: Text('Done', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                                  backgroundColor: Colors.green,
                                )
                              : ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0F7D3A),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  onPressed: () async {
                                    final success = await viewModel.confirmStockMovement(movement);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(success ? 'Stock movement confirmed & capacity updated live!' : (viewModel.errorMessage ?? 'Failed to confirm')),
                                        backgroundColor: success ? Colors.green : Colors.redAccent,
                                      ),
                                    );
                                  },
                                  child: const Text('Confirm', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
}
