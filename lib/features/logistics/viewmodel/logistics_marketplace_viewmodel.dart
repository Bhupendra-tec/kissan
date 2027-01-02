import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/delivery_request_model.dart';
import '../models/logistics_offer_model.dart';
import '../models/logistics_negotiation_model.dart';
import '../models/logistics_booking_model.dart';
import '../repository/logistics_marketplace_repository.dart';
import '../repository/logistics_marketplace_repository_impl.dart';

class LogisticsMarketplaceViewModel extends ChangeNotifier {
  final LogisticsMarketplaceRepository _repository;

  String? _transporterUid;
  List<DeliveryRequestModel> _incomingRequests = [];
  List<LogisticsOfferModel> _submittedOffers = [];
  List<LogisticsBookingModel> _bookings = [];

  bool _isLoading = true;
  String? _errorMessage;

  StreamSubscription<List<DeliveryRequestModel>>? _incomingSub;
  StreamSubscription<List<LogisticsOfferModel>>? _offersSub;
  StreamSubscription<List<LogisticsBookingModel>>? _bookingsSub;

  LogisticsMarketplaceViewModel({LogisticsMarketplaceRepository? repository})
      : _repository = repository ?? LogisticsMarketplaceRepositoryImpl();

  List<DeliveryRequestModel> get incomingRequests => _incomingRequests;
  List<LogisticsOfferModel> get submittedOffers => _submittedOffers;
  List<LogisticsBookingModel> get bookings => _bookings;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get availableRequestsCount => _incomingRequests.length;
  int get submittedOffersCount => _submittedOffers.length;
  int get activeNegotiationsCount => _submittedOffers.where((o) => o.status == 'countered' || o.status == 'pending').length;
  int get confirmedDeliveriesCount => _bookings.length;

  void initialize(String transporterUid) {
    if (_transporterUid == transporterUid && !_isLoading) return;

    _cancelSubscriptions();
    _transporterUid = transporterUid;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // 1. Incoming Pending Requests
    _incomingSub = _repository.streamIncomingRequests().listen(
      (data) {
        _incomingRequests = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _isLoading = false;
        _errorMessage = e.toString();
        notifyListeners();
      },
    );

    // 2. Submitted Offers by current Transporter
    _offersSub = _repository.streamTransporterSubmittedOffers(transporterUid).listen(
      (data) {
        _submittedOffers = data;
        notifyListeners();
      },
      onError: (_) {},
    );

    // 3. Confirmed Bookings for current Transporter
    _bookingsSub = _repository.streamTransporterBookings(transporterUid).listen(
      (data) {
        _bookings = data;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  Future<bool> submitOffer({
    required String requestId,
    required double offeredPrice,
    String? message,
    String? transporterName,
    String? transporterPhone,
  }) async {
    try {
      _errorMessage = null;
      final offer = LogisticsOfferModel(
        id: '',
        requestId: requestId,
        transporterUid: _transporterUid ?? (_repository.currentUid ?? ''),
        transporterName: transporterName ?? 'Logistics Partner',
        transporterPhone: transporterPhone ?? '',
        offeredPrice: offeredPrice,
        message: message,
        status: 'pending',
      );

      await _repository.submitTransporterOffer(offer);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> directAcceptRequest({
    required String requestId,
    required String transporterName,
    required double agreedPrice,
  }) async {
    try {
      _errorMessage = null;
      final uid = _transporterUid ?? (_repository.currentUid ?? '');
      await _repository.directAcceptRequestByTransporter(
        requestId: requestId,
        transporterUid: uid,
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

  Future<bool> markDeliveryAsDone(String requestId) async {
    try {
      _errorMessage = null;
      await _repository.markDeliveryAsDone(requestId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Stream<List<LogisticsNegotiationModel>> streamNegotiations(String offerId) {
    return _repository.streamNegotiationsForOffer(offerId);
  }

  Future<bool> submitCounterOffer(LogisticsNegotiationModel negotiation) async {
    try {
      _errorMessage = null;
      await _repository.submitCounterOffer(negotiation);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectOffer({required String offerId, required String requestId}) async {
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

  void _cancelSubscriptions() {
    _incomingSub?.cancel();
    _offersSub?.cancel();
    _bookingsSub?.cancel();
    _incomingSub = null;
    _offersSub = null;
    _bookingsSub = null;
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}
