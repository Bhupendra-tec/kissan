import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:kissan/features/authentication/data/models/app_user_model.dart';
import 'package:kissan/features/farmer/models/market_price_model.dart';
import '../models/buyer_order_model.dart';
import '../repository/buyer_dashboard_repository.dart';
import '../repository/buyer_dashboard_repository_impl.dart';

class BuyerDashboardViewModel extends ChangeNotifier {
  final BuyerDashboardRepository _repository;

  String? _currentUid;
  AppUserModel? _profile;
  List<BuyerOrderModel> _orders = [];
  List<MarketPriceModel> _marketPrices = [];
  String? _buyerTip;

  bool _isLoading = true;
  bool _isProfileLoading = true;
  bool _isOrdersLoading = true;
  bool _isMarketPricesLoading = true;

  String? _errorMessage;

  StreamSubscription<AppUserModel?>? _profileSub;
  StreamSubscription<List<BuyerOrderModel>>? _ordersSub;
  StreamSubscription<List<MarketPriceModel>>? _marketPricesSub;
  StreamSubscription<String?>? _buyerTipSub;

  BuyerDashboardViewModel({BuyerDashboardRepository? repository})
    : _repository = repository ?? BuyerDashboardRepositoryImpl();

  // Getters
  AppUserModel? get profile => _profile;
  List<BuyerOrderModel> get orders => _orders;
  List<MarketPriceModel> get marketPrices => _marketPrices;
  String? get buyerTip => _buyerTip;

  bool get isLoading => _isLoading;
  bool get isProfileLoading => _isProfileLoading;
  bool get isOrdersLoading => _isOrdersLoading;
  bool get isMarketPricesLoading => _isMarketPricesLoading;

  String? get errorMessage => _errorMessage;

  int get activeOrdersCount => _orders.length;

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
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (e) {
        _isProfileLoading = false;
        _errorMessage = 'Failed to load profile: $e';
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 2. Buyer Orders Stream
    _ordersSub = _repository.streamBuyerOrders(uid).listen(
      (ordersData) {
        _orders = ordersData;
        _isOrdersLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (e) {
        _isOrdersLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 3. Market Prices Stream
    _marketPricesSub = _repository.streamMarketPrices().listen(
      (pricesData) {
        _marketPrices = pricesData;
        _isMarketPricesLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (_) {
        _isMarketPricesLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 4. Buyer Tip Stream
    _buyerTipSub = _repository.streamBuyerTip().listen(
      (tipData) {
        _buyerTip = tipData;
        notifyListeners();
      },
      onError: (_) {},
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
    _isOrdersLoading = true;
    _isMarketPricesLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _checkOverallLoading() {
    _isLoading = _isProfileLoading && _isOrdersLoading && _isMarketPricesLoading;
  }

  void _cancelSubscriptions() {
    _profileSub?.cancel();
    _ordersSub?.cancel();
    _marketPricesSub?.cancel();
    _buyerTipSub?.cancel();

    _profileSub = null;
    _ordersSub = null;
    _marketPricesSub = null;
    _buyerTipSub = null;
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}
