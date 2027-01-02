import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:kissan/features/profile/farmer/model/farmer_profile_model.dart';
import 'package:kissan/features/add_product/model/product_model.dart';
import '../models/crop_model.dart';
import '../models/market_price_model.dart';
import '../models/agri_advisory_model.dart';
import '../repository/farmer_dashboard_repository.dart';
import '../repository/farmer_dashboard_repository_impl.dart';

class FarmerDashboardViewModel extends ChangeNotifier {
  final FarmerDashboardRepository _repository;

  String? _currentUid;
  FarmerProfileModel? _profile;
  List<CropModel> _crops = [];
  List<ProductModel> _products = [];
  List<MarketPriceModel> _marketPrices = [];
  AgriAdvisoryModel? _advisory;

  bool _isLoading = true;
  bool _isProfileLoading = true;
  bool _isCropsLoading = true;
  bool _isMarketPricesLoading = true;
  bool _isAdvisoryLoading = true;

  String? _profileError;
  String? _cropsError;
  String? _marketPricesError;
  String? _generalError;

  StreamSubscription<FarmerProfileModel?>? _profileSub;
  StreamSubscription<List<CropModel>>? _cropsSub;
  StreamSubscription<List<ProductModel>>? _productsSub;
  StreamSubscription<List<MarketPriceModel>>? _marketPricesSub;
  StreamSubscription<AgriAdvisoryModel?>? _advisorySub;

  FarmerDashboardViewModel({FarmerDashboardRepository? repository})
    : _repository = repository ?? FarmerDashboardRepositoryImpl();

  // Getters
  FarmerProfileModel? get profile => _profile;
  List<CropModel> get crops => _crops;
  List<ProductModel> get products => _products;
  List<MarketPriceModel> get marketPrices => _marketPrices;
  AgriAdvisoryModel? get advisory => _advisory;

  bool get isLoading => _isLoading;
  bool get isProfileLoading => _isProfileLoading;
  bool get isCropsLoading => _isCropsLoading;
  bool get isMarketPricesLoading => _isMarketPricesLoading;
  bool get isAdvisoryLoading => _isAdvisoryLoading;

  String? get profileError => _profileError;
  String? get cropsError => _cropsError;
  String? get marketPricesError => _marketPricesError;
  String? get generalError => _generalError;

  int get activeCropsCount => _crops.length;
  int get activeProductsCount => _products.length;

  void initialize(String uid) {
    if (_currentUid == uid && !_isLoading) return;

    _cancelSubscriptions();
    _currentUid = uid;
    _resetStates();

    // 1. Profile Stream
    _profileSub = _repository.streamProfile(uid).listen(
      (profileData) {
        _profile = profileData;
        _isProfileLoading = false;
        _profileError = null;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (e) {
        _isProfileLoading = false;
        _profileError = 'Failed to load profile: $e';
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 2. Crops Stream
    _cropsSub = _repository.streamCrops(uid).listen(
      (cropsData) {
        _crops = cropsData;
        _isCropsLoading = false;
        _cropsError = null;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (e) {
        _isCropsLoading = false;
        _cropsError = 'Failed to load crops: $e';
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 3. Products Stream
    _productsSub = _repository.streamFarmerProducts(uid).listen(
      (productsData) {
        _products = productsData;
        notifyListeners();
      },
      onError: (_) {},
    );

    // 4. Market Prices Stream
    _marketPricesSub = _repository.streamMarketPrices().listen(
      (pricesData) {
        _marketPrices = pricesData;
        _isMarketPricesLoading = false;
        _marketPricesError = null;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (e) {
        _isMarketPricesLoading = false;
        _marketPricesError = 'Failed to load market prices: $e';
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 5. Advisory Stream
    _advisorySub = _repository.streamLatestAdvisory().listen(
      (advisoryData) {
        _advisory = advisoryData;
        _isAdvisoryLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (_) {
        _isAdvisoryLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
    );
  }

  void refreshData() {
    if (_currentUid != null) {
      final uid = _currentUid!;
      _currentUid = null;
      initialize(uid);
    }
  }

  void _resetStates() {
    _isLoading = true;
    _isProfileLoading = true;
    _isCropsLoading = true;
    _isMarketPricesLoading = true;
    _isAdvisoryLoading = true;
    _profileError = null;
    _cropsError = null;
    _marketPricesError = null;
    _generalError = null;
    notifyListeners();
  }

  void _checkOverallLoading() {
    _isLoading = _isProfileLoading && _isCropsLoading && _isMarketPricesLoading;
  }

  void _cancelSubscriptions() {
    _profileSub?.cancel();
    _cropsSub?.cancel();
    _productsSub?.cancel();
    _marketPricesSub?.cancel();
    _advisorySub?.cancel();

    _profileSub = null;
    _cropsSub = null;
    _productsSub = null;
    _marketPricesSub = null;
    _advisorySub = null;
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}
