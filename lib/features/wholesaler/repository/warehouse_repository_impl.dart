import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/warehouse_model.dart';
import '../model/stock_movement_model.dart';
import 'warehouse_repository.dart';

class WarehouseRepositoryImpl implements WarehouseRepository {
  final FirebaseFirestore _firestore;

  WarehouseRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<List<WarehouseModel>> streamWarehouses(String wholesalerId) {
    return _firestore
        .collection('warehouses')
        .where('wholesalerId', isEqualTo: wholesalerId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => WarehouseModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<List<WarehouseModel>> fetchWarehouses(String wholesalerId) async {
    try {
      final snapshot = await _firestore
          .collection('warehouses')
          .where('wholesalerId', isEqualTo: wholesalerId)
          .get();
      return snapshot.docs
          .map((doc) => WarehouseModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch warehouses: $e');
    }
  }

  @override
  Future<WarehouseModel?> fetchWarehouseById(String warehouseId) async {
    try {
      final doc = await _firestore.collection('warehouses').doc(warehouseId).get();
      if (doc.exists && doc.data() != null) {
        return WarehouseModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch warehouse details: $e');
    }
  }

  @override
  Future<void> createWarehouse(WarehouseModel warehouse) async {
    try {
      await _firestore.collection('warehouses').add(warehouse.toMap());
    } catch (e) {
      throw Exception('Failed to create warehouse: $e');
    }
  }

  @override
  Future<void> updateWarehouse(WarehouseModel warehouse) async {
    try {
      // Validate that total capacity is not reduced below currently occupied capacity
      final doc = await _firestore.collection('warehouses').doc(warehouse.warehouseId).get();
      if (doc.exists && doc.data() != null) {
        final currentOccupied = (doc.data()!['occupiedCapacityTonnes'] as num?)?.toDouble() ?? 0.0;
        if (warehouse.totalCapacityTonnes < currentOccupied) {
          throw Exception('Cannot reduce total capacity below currently occupied capacity ($currentOccupied tonnes).');
        }
      }

      await _firestore
          .collection('warehouses')
          .doc(warehouse.warehouseId)
          .update(warehouse.toMap());
    } catch (e) {
      throw Exception('Failed to update warehouse: $e');
    }
  }

  @override
  Future<void> deactivateWarehouse(String warehouseId) async {
    try {
      await _firestore.collection('warehouses').doc(warehouseId).update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to deactivate warehouse: $e');
    }
  }

  @override
  Stream<List<StockMovementModel>> streamStockMovements(String warehouseId) {
    return _firestore
        .collection('stock_movements')
        .where('warehouseId', isEqualTo: warehouseId)
        .orderBy('movementDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => StockMovementModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<void> createStockMovement(StockMovementModel movement) async {
    try {
      await _firestore.collection('stock_movements').add(movement.toMap());
    } catch (e) {
      throw Exception('Failed to create stock movement: $e');
    }
  }

  @override
  Future<void> confirmStockMovement(StockMovementModel movement) async {
    final movementRef = _firestore.collection('stock_movements').doc(movement.movementId);
    final warehouseRef = _firestore.collection('warehouses').doc(movement.warehouseId);

    await _firestore.runTransaction((transaction) async {
      final movementSnapshot = await transaction.get(movementRef);
      if (!movementSnapshot.exists) {
        throw Exception('Stock movement record does not exist.');
      }

      final currentStatus = movementSnapshot.data()?['status'] ?? 'pending';
      if (currentStatus == 'confirmed') {
        throw Exception('This stock movement has already been confirmed.');
      }

      final warehouseSnapshot = await transaction.get(warehouseRef);
      if (!warehouseSnapshot.exists) {
        throw Exception('Warehouse does not exist.');
      }

      final warehouseData = warehouseSnapshot.data()!;
      final totalCapacity = (warehouseData['totalCapacityTonnes'] as num?)?.toDouble() ?? 0.0;
      final occupiedCapacity = (warehouseData['occupiedCapacityTonnes'] as num?)?.toDouble() ?? 0.0;

      double newOccupied = occupiedCapacity;
      if (movement.movementType == 'received') {
        newOccupied += movement.quantityTonnes;
        if (newOccupied > totalCapacity) {
          throw Exception('Receiving ${movement.quantityTonnes} tonnes exceeds available capacity (${totalCapacity - occupiedCapacity} tonnes remaining).');
        }
      } else if (movement.movementType == 'dispatched') {
        newOccupied -= movement.quantityTonnes;
        if (newOccupied < 0) {
          throw Exception('Dispatched quantity (${movement.quantityTonnes} tonnes) exceeds currently occupied stock ($occupiedCapacity tonnes).');
        }
      }

      // Update warehouse occupied capacity
      transaction.update(warehouseRef, {
        'occupiedCapacityTonnes': newOccupied,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update stock movement status
      transaction.update(movementRef, {
        'status': 'confirmed',
        'confirmedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
