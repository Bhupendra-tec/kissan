import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:kissan/features/profile/logistics/model/logistics_profile_model.dart';
import '../models/delivery_request_model.dart';
import '../models/logistics_settlement_model.dart';
import '../repository/logistics_dashboard_repository.dart';
import '../repository/logistics_dashboard_repository_impl.dart';

class LogisticsDashboardViewModel extends ChangeNotifier {
  final LogisticsDashboardRepository _repository;

  String? _currentUid;
  LogisticsProfileModel? _profile;
  List<DeliveryRequestModel> _availableBids = [];
  DeliveryRequestModel? _activeMission;
  List<LogisticsSettlementModel> _settlements = [];

  bool _isLoading = true;
  bool _isProfileLoading = true;
  bool _isBidsLoading = true;
  bool _isSettlementsLoading = true;

  String? _errorMessage;

  StreamSubscription<LogisticsProfileModel?>? _profileSub;
  StreamSubscription<List<DeliveryRequestModel>>? _bidsSub;
  StreamSubscription<DeliveryRequestModel?>? _activeMissionSub;
  StreamSubscription<List<LogisticsSettlementModel>>? _settlementsSub;

  LogisticsDashboardViewModel({LogisticsDashboardRepository? repository})
      : _repository = repository ?? LogisticsDashboardRepositoryImpl();

  // Getters
  LogisticsProfileModel? get profile => _profile;
  List<DeliveryRequestModel> get availableBids => _availableBids;
  DeliveryRequestModel? get activeMission => _activeMission;
  List<LogisticsSettlementModel> get settlements => _settlements;

  bool get isLoading => _isLoading;
  bool get isProfileLoading => _isProfileLoading;
  bool get isBidsLoading => _isBidsLoading;
  bool get isSettlementsLoading => _isSettlementsLoading;

  String? get errorMessage => _errorMessage;

  // Stats Grid Computed Metrics
  double get totalWalletBalance {
    return _settlements.fold(0.0, (sum, s) => sum + s.amount);
  }

  int get activeTripCount => _activeMission != null ? 1 : 0;
  int get availableLoadsCount => _availableBids.length;
  double get onTimeScore => 99.4;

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

    // 2. Available Freight Bids Stream
    _bidsSub = _repository.streamAvailableBids().listen(
      (bidsData) {
        _availableBids = bidsData;
        _isBidsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (_) {
        _isBidsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 3. Active Mission Stream
    _activeMissionSub = _repository.streamActiveMission(uid).listen(
      (missionData) {
        _activeMission = missionData;
        notifyListeners();
      },
      onError: (_) {},
    );

    // 4. Settlements Stream
    _settlementsSub = _repository.streamSettlements(uid).listen(
      (settlementsData) {
        _settlements = settlementsData;
        _isSettlementsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (_) {
        _isSettlementsLoading = false;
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
    _isBidsLoading = true;
    _isSettlementsLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _checkOverallLoading() {
    _isLoading = _isProfileLoading && _isBidsLoading && _isSettlementsLoading;
  }

  void _cancelSubscriptions() {
    _profileSub?.cancel();
    _bidsSub?.cancel();
    _activeMissionSub?.cancel();
    _settlementsSub?.cancel();

    _profileSub = null;
    _bidsSub = null;
    _activeMissionSub = null;
    _settlementsSub = null;
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}
