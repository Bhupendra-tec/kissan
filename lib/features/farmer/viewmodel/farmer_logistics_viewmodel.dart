import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:kissan/features/logistics/models/delivery_request_model.dart';
import 'package:kissan/features/logistics/models/logistics_offer_model.dart';
import 'package:kissan/features/logistics/repository/logistics_marketplace_repository.dart';
import 'package:kissan/features/logistics/repository/logistics_marketplace_repository_impl.dart';

class FarmerLogisticsViewModel extends ChangeNotifier {
  final LogisticsMarketplaceRepository _repository;

  String? _farmerUid;
  List<DeliveryRequestModel> _requests = [];
  bool _isLoading = true;
  String? _errorMessage;

  StreamSubscription<List<DeliveryRequestModel>>? _requestsSub;

  FarmerLogisticsViewModel({LogisticsMarketplaceRepository? repository})
      : _repository = repository ?? LogisticsMarketplaceRepositoryImpl();

  List<DeliveryRequestModel> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get activeRequestsCount {
    return _requests.where((r) {
      final s = r.status.toLowerCase();
      return s == 'pending' || s == 'broadcasting' || s == 'receiving_offers' || s == 'negotiating';
    }).length;
  }

  int get receivedOffersCount {
    return _requests.where((r) {
      final s = r.status.toLowerCase();
      return r.offersCount > 0 ||
          s == 'confirmed' ||
          s == 'assigned' ||
          s == 'in_transit' ||
          s == 'done' ||
          s == 'completed';
    }).length;
  }

  int get pendingNegotiationsCount {
    return _requests.where((r) {
      final s = r.status.toLowerCase();
      return s == 'negotiating';
    }).length;
  }

  void initialize(String farmerUid) {
    if (_farmerUid == farmerUid && !_isLoading) return;

    _requestsSub?.cancel();
    _farmerUid = farmerUid;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _requestsSub = _repository.streamFarmerRequests(farmerUid).listen(
      (data) {
        _requests = data;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        _isLoading = false;
        _errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  Future<bool> createRequest(DeliveryRequestModel request) async {
    try {
      _errorMessage = null;
      await _repository.createDeliveryRequest(request);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> acceptTransporterOffer({
    required String requestId,
    required String offerId,
    required String transporterUid,
    required String transporterName,
    required double agreedPrice,
  }) async {
    try {
      _errorMessage = null;
      await _repository.acceptOffer(
        requestId: requestId,
        offerId: offerId,
        transporterUid: transporterUid,
        transporterName: transporterName,
        agreedPrice: agreedPrice,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectTransporterOffer({
    required String offerId,
    required String requestId,
  }) async {
    try {
      _errorMessage = null;
      await _repository.rejectOffer(offerId: offerId, requestId: requestId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Stream<List<LogisticsOfferModel>> streamOffers(String requestId) {
    return _repository.streamOffersForRequest(requestId);
  }

  @override
  void dispose() {
    _requestsSub?.cancel();
    super.dispose();
  }
}
