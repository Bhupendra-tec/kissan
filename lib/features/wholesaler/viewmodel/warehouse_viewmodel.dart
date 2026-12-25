import 'dart:async';
import 'package:flutter/foundation.dart';
import '../model/warehouse_model.dart';
import '../model/stock_movement_model.dart';
import '../repository/warehouse_repository.dart';
import '../repository/warehouse_repository_impl.dart';

class WarehouseViewModel extends ChangeNotifier {
  final WarehouseRepository _repository;
  final String _wholesalerId;

  List<WarehouseModel> _warehouses = [];
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<List<WarehouseModel>>? _warehouseSubscription;

  // Selected warehouse stock movements stream
  List<StockMovementModel> _stockMovements = [];
  StreamSubscription<List<StockMovementModel>>? _movementSubscription;
  String? _selectedWarehouseId;

  WarehouseViewModel({
    required String wholesalerId,
    WarehouseRepository? repository,
  })  : _wholesalerId = wholesalerId,
        _repository = repository ?? WarehouseRepositoryImpl() {
    _init();
  }

  List<WarehouseModel> get warehouses => _warehouses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<StockMovementModel> get stockMovements => _stockMovements;
  String? get selectedWarehouseId => _selectedWarehouseId;

  // Dashboard Summary Metrics
  int get totalWarehouses => _warehouses.where((w) => w.isActive).length;
  double get totalCapacityTonnes => _warehouses.where((w) => w.isActive).fold(0.0, (sum, w) => sum + w.totalCapacityTonnes);
  double get occupiedCapacityTonnes => _warehouses.where((w) => w.isActive).fold(0.0, (sum, w) => sum + w.occupiedCapacityTonnes);
  double get availableCapacityTonnes => (totalCapacityTonnes - occupiedCapacityTonnes).clamp(0.0, totalCapacityTonnes);
  double get overallUtilization => totalCapacityTonnes > 0 ? (occupiedCapacityTonnes / totalCapacityTonnes * 100).clamp(0.0, 100.0) : 0.0;

  void _init() {
    if (_wholesalerId.isEmpty) {
      _isLoading = false;
      _errorMessage = 'Invalid wholesaler ID.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _warehouseSubscription = _repository.streamWarehouses(_wholesalerId).listen(
      (warehousesList) {
        _warehouses = warehousesList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  void selectWarehouse(String warehouseId) {
    if (_selectedWarehouseId == warehouseId) return;
    _selectedWarehouseId = warehouseId;
    _movementSubscription?.cancel();

    _movementSubscription = _repository.streamStockMovements(warehouseId).listen(
      (movements) {
        _stockMovements = movements;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
    notifyListeners();
  }

  Future<bool> createWarehouse({
    required String name,
    required String address,
    required String province,
    required String district,
    required String municipality,
    required String ward,
    double? latitude,
    double? longitude,
    required double totalCapacityTonnes,
    required String storageType,
  }) async {
    try {
      _errorMessage = null;
      final newWarehouse = WarehouseModel(
        warehouseId: '',
        wholesalerId: _wholesalerId,
        name: name,
        address: address,
        province: province,
        district: district,
        municipality: municipality,
        ward: ward,
        latitude: latitude,
        longitude: longitude,
        totalCapacityTonnes: totalCapacityTonnes,
        occupiedCapacityTonnes: 0.0,
        storageType: storageType,
        isActive: true,
        createdAt: DateTime.now(),
      );

      await _repository.createWarehouse(newWarehouse);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateWarehouse(WarehouseModel warehouse) async {
    try {
      _errorMessage = null;
      await _repository.updateWarehouse(warehouse);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deactivateWarehouse(String warehouseId) async {
    try {
      _errorMessage = null;
      await _repository.deactivateWarehouse(warehouseId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> recordStockMovement({
    required String warehouseId,
    required String product,
    required double quantityTonnes,
    required String movementType, // 'received' or 'dispatched'
    required String recordedBy,
  }) async {
    try {
      _errorMessage = null;
      final movement = StockMovementModel(
        movementId: '',
        warehouseId: warehouseId,
        wholesalerId: _wholesalerId,
        product: product,
        quantityTonnes: quantityTonnes,
        movementType: movementType,
        status: 'pending',
        movementDate: DateTime.now(),
        recordedBy: recordedBy,
      );

      await _repository.createStockMovement(movement);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> confirmStockMovement(StockMovementModel movement) async {
    try {
      _errorMessage = null;
      await _repository.confirmStockMovement(movement);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _warehouseSubscription?.cancel();
    _movementSubscription?.cancel();
    super.dispose();
  }
}
