import '../model/warehouse_model.dart';
import '../model/stock_movement_model.dart';

abstract class WarehouseRepository {
  Stream<List<WarehouseModel>> streamWarehouses(String wholesalerId);
  Future<List<WarehouseModel>> fetchWarehouses(String wholesalerId);
  Future<WarehouseModel?> fetchWarehouseById(String warehouseId);
  Future<void> createWarehouse(WarehouseModel warehouse);
  Future<void> updateWarehouse(WarehouseModel warehouse);
  Future<void> deactivateWarehouse(String warehouseId);
  
  Stream<List<StockMovementModel>> streamStockMovements(String warehouseId);
  Future<void> createStockMovement(StockMovementModel movement);
  Future<void> confirmStockMovement(StockMovementModel movement);
}
