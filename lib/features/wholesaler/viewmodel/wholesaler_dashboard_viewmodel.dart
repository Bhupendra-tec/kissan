import 'dart:async';
import 'package:flutter/foundation.dart';
import '../model/wholesaler_profile_model.dart';
import '../model/wholesaler_rfq_model.dart';
import '../model/wholesaler_contract_model.dart';
import '../model/wholesaler_negotiation_model.dart';
import '../model/stock_movement_model.dart';
import '../repository/wholesaler_dashboard_repository.dart';
import '../repository/wholesaler_dashboard_repository_impl.dart';

class WholesalerDashboardViewModel extends ChangeNotifier {
  final WholesalerDashboardRepository _repository;

  String? _currentUid;
  WholesalerProfileModel? _profile;
  List<WholesalerRfqModel> _activeRfqs = [];
  List<WholesalerNegotiationModel> _negotiations = [];
  List<WholesalerContractModel> _contracts = [];
  List<StockMovementModel> _recentTransactions = [];

  bool _isLoading = true;
  bool _isProfileLoading = true;
  bool _isRfqsLoading = true;
  bool _isNegotiationsLoading = true;
  bool _isContractsLoading = true;
  bool _isTransactionsLoading = true;

  String? _errorMessage;

  StreamSubscription<WholesalerProfileModel?>? _profileSub;
  StreamSubscription<List<WholesalerRfqModel>>? _rfqsSub;
  StreamSubscription<List<WholesalerNegotiationModel>>? _negotiationsSub;
  StreamSubscription<List<WholesalerContractModel>>? _contractsSub;
  StreamSubscription<List<StockMovementModel>>? _transactionsSub;

  WholesalerDashboardViewModel({WholesalerDashboardRepository? repository})
    : _repository = repository ?? WholesalerDashboardRepositoryImpl();

  // Getters
  WholesalerProfileModel? get profile => _profile;
  List<WholesalerRfqModel> get activeRfqs => _activeRfqs;
  List<WholesalerNegotiationModel> get negotiations => _negotiations;
  List<WholesalerContractModel> get contracts => _contracts;
  List<StockMovementModel> get recentTransactions => _recentTransactions;

  bool get isLoading => _isLoading;
  bool get isProfileLoading => _isProfileLoading;
  bool get isRfqsLoading => _isRfqsLoading;
  bool get isNegotiationsLoading => _isNegotiationsLoading;
  bool get isContractsLoading => _isContractsLoading;
  bool get isTransactionsLoading => _isTransactionsLoading;

  String? get errorMessage => _errorMessage;

  // Computed Metrics for Wholesaler Overview Grid
  double get totalProcurementVolume {
    final receivedSum = _recentTransactions
        .where((t) => t.movementType.toLowerCase() == 'received')
        .fold(0.0, (sum, t) => sum + t.quantityTonnes);

    if (receivedSum > 0) return receivedSum;
    if (_profile != null && _profile!.annualIntake > 0) {
      return _profile!.annualIntake.toDouble();
    }
    return 0.0;
  }

  int get activeRfqsCount => _activeRfqs.length;
  int get pendingNegotiationsCount =>
      _negotiations.where((n) => n.status.toLowerCase() == 'pending').length;
  int get activeContractsCount => _contracts.length;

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

    // 2. RFQs Stream
    _rfqsSub = _repository.streamActiveRfqs(uid).listen(
      (rfqData) {
        _activeRfqs = rfqData;
        _isRfqsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (_) {
        _isRfqsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 3. Negotiations Stream
    _negotiationsSub = _repository.streamNegotiations(uid).listen(
      (negData) {
        _negotiations = negData;
        _isNegotiationsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (_) {
        _isNegotiationsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 4. Contracts Stream
    _contractsSub = _repository.streamContracts(uid).listen(
      (contractData) {
        _contracts = contractData;
        _isContractsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (_) {
        _isContractsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
    );

    // 5. Recent Transactions Stream
    _transactionsSub = _repository.streamRecentTransactions(uid).listen(
      (txnData) {
        _recentTransactions = txnData;
        _isTransactionsLoading = false;
        _checkOverallLoading();
        notifyListeners();
      },
      onError: (_) {
        _isTransactionsLoading = false;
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
    _isRfqsLoading = true;
    _isNegotiationsLoading = true;
    _isContractsLoading = true;
    _isTransactionsLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _checkOverallLoading() {
    _isLoading = _isProfileLoading &&
        _isRfqsLoading &&
        _isNegotiationsLoading &&
        _isContractsLoading &&
        _isTransactionsLoading;
  }

  void _cancelSubscriptions() {
    _profileSub?.cancel();
    _rfqsSub?.cancel();
    _negotiationsSub?.cancel();
    _contractsSub?.cancel();
    _transactionsSub?.cancel();

    _profileSub = null;
    _rfqsSub = null;
    _negotiationsSub = null;
    _contractsSub = null;
    _transactionsSub = null;
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}
