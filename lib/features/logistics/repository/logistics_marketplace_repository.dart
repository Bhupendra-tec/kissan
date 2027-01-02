import '../models/delivery_request_model.dart';
import '../models/logistics_offer_model.dart';
import '../models/logistics_negotiation_model.dart';
import '../models/logistics_booking_model.dart';

abstract class LogisticsMarketplaceRepository {
  String? get currentUid;

  Future<String> createDeliveryRequest(DeliveryRequestModel request);

  Stream<List<DeliveryRequestModel>> streamFarmerRequests(String farmerUid);

  Stream<List<DeliveryRequestModel>> streamIncomingRequests();

  Stream<List<LogisticsOfferModel>> streamOffersForRequest(String requestId);

  Stream<List<LogisticsOfferModel>> streamTransporterSubmittedOffers(String transporterUid);

  Future<String> submitTransporterOffer(LogisticsOfferModel offer);

  Stream<List<LogisticsNegotiationModel>> streamNegotiationsForOffer(String offerId);

  Future<void> submitCounterOffer(LogisticsNegotiationModel negotiation);

  Future<void> acceptOffer({
    required String requestId,
    required String offerId,
    required String transporterUid,
    required String transporterName,
    required double agreedPrice,
  });

  Future<void> rejectOffer({
    required String offerId,
    required String requestId,
  });

  Future<void> directAcceptRequestByTransporter({
    required String requestId,
    required String transporterUid,
    required String transporterName,
    required double agreedPrice,
  });

  Future<void> markDeliveryAsDone(String requestId);

  Stream<List<LogisticsBookingModel>> streamTransporterBookings(String transporterUid);
}
