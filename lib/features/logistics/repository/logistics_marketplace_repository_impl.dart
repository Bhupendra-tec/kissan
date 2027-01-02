import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/delivery_request_model.dart';
import '../models/logistics_offer_model.dart';
import '../models/logistics_negotiation_model.dart';
import '../models/logistics_booking_model.dart';
import 'logistics_marketplace_repository.dart';

class LogisticsMarketplaceRepositoryImpl implements LogisticsMarketplaceRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  // Shared in-memory cache to guarantee instant local persistence and testing fallback
  static final List<DeliveryRequestModel> _localRequestsCache = [];
  static final List<LogisticsOfferModel> _localOffersCache = [];

  LogisticsMarketplaceRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  Future<void> _ensureAuth() async {
    if (_auth.currentUser == null) {
      try {
        await _auth.signInAnonymously();
      } catch (e) {
        debugPrint('Anonymous Auth fallback info: $e');
      }
    }
  }

  @override
  Future<String> createDeliveryRequest(DeliveryRequestModel request) async {
    await _ensureAuth();
    final docRef = _firestore.collection('logistics_requests').doc();
    final activeUid = _auth.currentUser?.uid ?? currentUid ?? '';
    final uidToUse = (request.requesterUid.isNotEmpty && request.requesterUid != 'farmer_demo')
        ? request.requesterUid
        : (activeUid.isNotEmpty ? activeUid : 'farmer_demo');

    final requestWithId = DeliveryRequestModel(
      id: docRef.id,
      requesterUid: uidToUse,
      farmerName: request.farmerName.isNotEmpty ? request.farmerName : 'Farmer',
      title: request.title,
      quantity: request.quantity,
      unit: request.unit,
      meta: request.meta,
      tag: request.tag,
      pickupLocation: request.pickupLocation,
      destinationLocation: request.destinationLocation,
      pickupLat: request.pickupLat,
      pickupLng: request.pickupLng,
      destLat: request.destLat,
      destLng: request.destLng,
      distanceKm: request.distanceKm,
      distanceText: request.distanceText,
      offerPrice: request.offerPrice,
      priceLabel: request.priceLabel,
      pickupDate: request.pickupDate,
      instructions: request.instructions,
      status: 'pending',
      offersCount: 0,
      createdAt: DateTime.now(),
    );

    // Always add to local cache for instant UI availability
    _localRequestsCache.removeWhere((r) => r.id == requestWithId.id);
    _localRequestsCache.insert(0, requestWithId);

    try {
      await docRef.set(requestWithId.toMap());
    } catch (e) {
      debugPrint('Firestore createDeliveryRequest warning: $e');
    }

    return requestWithId.id;
  }

  @override
  Stream<List<DeliveryRequestModel>> streamFarmerRequests(String farmerUid) {
    return _firestore
        .collection('logistics_requests')
        .snapshots()
        .map((snapshot) {
      final remoteList = snapshot.docs
          .map((doc) => DeliveryRequestModel.fromMap(doc.data(), doc.id))
          .toList();

      // Update local cache from remote snapshot updates
      for (final remote in remoteList) {
        final idx = _localRequestsCache.indexWhere((r) => r.id == remote.id);
        if (idx != -1) {
          _localRequestsCache[idx] = remote;
        } else {
          _localRequestsCache.add(remote);
        }
      }

      final combined = <DeliveryRequestModel>[];
      final seenIds = <String>{};

      for (final req in _localRequestsCache) {
        if (farmerUid.isEmpty ||
            farmerUid == 'farmer_demo' ||
            req.requesterUid == farmerUid ||
            req.requesterUid.isEmpty ||
            req.requesterUid == 'farmer_demo') {
          if (seenIds.add(req.id)) {
            combined.add(req);
          }
        }
      }

      for (final req in remoteList) {
        if (farmerUid.isEmpty ||
            farmerUid == 'farmer_demo' ||
            req.requesterUid == farmerUid ||
            req.requesterUid.isEmpty ||
            req.requesterUid == 'farmer_demo') {
          if (seenIds.add(req.id)) {
            combined.add(req);
          }
        }
      }

      return combined;
    });
  }

  @override
  Stream<List<DeliveryRequestModel>> streamIncomingRequests() {
    return _firestore
        .collection('logistics_requests')
        .snapshots()
        .map((snapshot) {
      final remoteList = snapshot.docs
          .map((doc) => DeliveryRequestModel.fromMap(doc.data(), doc.id))
          .where((r) => r.status == 'pending')
          .toList();

      final combined = <DeliveryRequestModel>[];
      final seenIds = <String>{};

      for (final req in _localRequestsCache) {
        if (req.status == 'pending') {
          if (seenIds.add(req.id)) {
            combined.add(req);
          }
        }
      }

      for (final req in remoteList) {
        if (seenIds.add(req.id)) {
          combined.add(req);
        }
      }

      return combined;
    });
  }

  @override
  Stream<List<LogisticsOfferModel>> streamOffersForRequest(String requestId) {
    return _firestore
        .collection('logistics_offers')
        .snapshots()
        .map((snapshot) {
      final remoteList = snapshot.docs
          .map((doc) => LogisticsOfferModel.fromMap(doc.data(), doc.id))
          .where((o) => o.requestId == requestId)
          .toList();

      final combined = <LogisticsOfferModel>[];
      final seenIds = <String>{};

      for (final offer in _localOffersCache) {
        if (offer.requestId == requestId) {
          if (seenIds.add(offer.id)) {
            combined.add(offer);
          }
        }
      }

      for (final offer in remoteList) {
        if (seenIds.add(offer.id)) {
          combined.add(offer);
        }
      }

      return combined;
    });
  }

  @override
  Stream<List<LogisticsOfferModel>> streamTransporterSubmittedOffers(String transporterUid) {
    return _firestore
        .collection('logistics_offers')
        .snapshots()
        .map((snapshot) {
      final remoteList = snapshot.docs
          .map((doc) => LogisticsOfferModel.fromMap(doc.data(), doc.id))
          .where((o) => o.transporterUid == transporterUid || transporterUid.isEmpty)
          .toList();

      final combined = <LogisticsOfferModel>[];
      final seenIds = <String>{};

      for (final offer in _localOffersCache) {
        if (offer.transporterUid == transporterUid || transporterUid.isEmpty) {
          if (seenIds.add(offer.id)) {
            combined.add(offer);
          }
        }
      }

      for (final offer in remoteList) {
        if (seenIds.add(offer.id)) {
          combined.add(offer);
        }
      }

      return combined;
    });
  }

  @override
  Future<String> submitTransporterOffer(LogisticsOfferModel offer) async {
    await _ensureAuth();
    final offerRef = _firestore.collection('logistics_offers').doc();
    final requestRef = _firestore.collection('logistics_requests').doc(offer.requestId);

    final activeUid = _auth.currentUser?.uid ?? currentUid ?? 'driver_demo';
    final offerWithId = LogisticsOfferModel(
      id: offerRef.id,
      requestId: offer.requestId,
      transporterUid: offer.transporterUid.isNotEmpty ? offer.transporterUid : activeUid,
      transporterName: offer.transporterName,
      transporterPhone: offer.transporterPhone,
      transporterRating: offer.transporterRating,
      offeredPrice: offer.offeredPrice,
      distanceKm: offer.distanceKm,
      message: offer.message,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    _localOffersCache.removeWhere((o) => o.id == offerWithId.id);
    _localOffersCache.insert(0, offerWithId);

    // Update local request offers count
    final reqIdx = _localRequestsCache.indexWhere((r) => r.id == offer.requestId);
    if (reqIdx != -1) {
      final r = _localRequestsCache[reqIdx];
      _localRequestsCache[reqIdx] = DeliveryRequestModel(
        id: r.id,
        requesterUid: r.requesterUid,
        farmerName: r.farmerName,
        title: r.title,
        quantity: r.quantity,
        unit: r.unit,
        meta: r.meta,
        tag: r.tag,
        pickupLocation: r.pickupLocation,
        destinationLocation: r.destinationLocation,
        pickupLat: r.pickupLat,
        pickupLng: r.pickupLng,
        destLat: r.destLat,
        destLng: r.destLng,
        distanceKm: r.distanceKm,
        distanceText: r.distanceText,
        offerPrice: r.offerPrice,
        priceLabel: r.priceLabel,
        pickupDate: r.pickupDate,
        instructions: r.instructions,
        status: 'receiving_offers',
        offersCount: r.offersCount + 1,
        transporterUid: r.transporterUid,
        transporterName: r.transporterName,
        createdAt: r.createdAt,
      );
    }

    try {
      await offerRef.set(offerWithId.toMap());
      await requestRef.set({
        'offersCount': FieldValue.increment(1),
        'status': 'receiving_offers',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore submitTransporterOffer warning: $e');
    }

    return offerWithId.id;
  }

  @override
  Stream<List<LogisticsNegotiationModel>> streamNegotiationsForOffer(String offerId) {
    return _firestore
        .collection('logistics_negotiations')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => LogisticsNegotiationModel.fromMap(doc.data(), doc.id))
          .where((n) => n.offerId == offerId)
          .toList();
    });
  }

  @override
  Future<void> submitCounterOffer(LogisticsNegotiationModel negotiation) async {
    await _ensureAuth();
    final docRef = _firestore.collection('logistics_negotiations').doc();
    final activeUid = _auth.currentUser?.uid ?? currentUid ?? '';
    final itemWithId = LogisticsNegotiationModel(
      id: docRef.id,
      requestId: negotiation.requestId,
      offerId: negotiation.offerId,
      senderUid: negotiation.senderUid.isNotEmpty ? negotiation.senderUid : activeUid,
      senderRole: negotiation.senderRole,
      senderName: negotiation.senderName,
      proposedPrice: negotiation.proposedPrice,
      message: negotiation.message,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    try {
      await docRef.set(itemWithId.toMap());
    } catch (e) {
      debugPrint('Firestore submitCounterOffer warning: $e');
    }
  }

  @override
  Future<void> acceptOffer({
    required String requestId,
    required String offerId,
    required String transporterUid,
    required String transporterName,
    required double agreedPrice,
  }) async {
    await _ensureAuth();
    // Update local cache item
    final reqIdx = _localRequestsCache.indexWhere((r) => r.id == requestId);
    if (reqIdx != -1) {
      final r = _localRequestsCache[reqIdx];
      _localRequestsCache[reqIdx] = DeliveryRequestModel(
        id: r.id,
        requesterUid: r.requesterUid,
        farmerName: r.farmerName,
        title: r.title,
        quantity: r.quantity,
        unit: r.unit,
        meta: r.meta,
        tag: r.tag,
        pickupLocation: r.pickupLocation,
        destinationLocation: r.destinationLocation,
        pickupLat: r.pickupLat,
        pickupLng: r.pickupLng,
        destLat: r.destLat,
        destLng: r.destLng,
        distanceKm: r.distanceKm,
        distanceText: r.distanceText,
        offerPrice: agreedPrice,
        priceLabel: r.priceLabel,
        pickupDate: r.pickupDate,
        instructions: r.instructions,
        status: 'confirmed',
        offersCount: r.offersCount,
        transporterUid: transporterUid,
        transporterName: transporterName,
        createdAt: r.createdAt,
      );
    }

    try {
      final requestRef = _firestore.collection('logistics_requests').doc(requestId);
      final offerRef = _firestore.collection('logistics_offers').doc(offerId);
      final bookingRef = _firestore.collection('logistics_bookings').doc();
      final settlementRef = _firestore.collection('logistics_settlements').doc();

      // Directly set/merge on request document to guarantee status updates to 'confirmed'
      await requestRef.set({
        'status': 'confirmed',
        'transporterUid': transporterUid,
        'transporterName': transporterName,
        'offerPrice': agreedPrice,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await offerRef.set({
        'status': 'accepted',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final booking = LogisticsBookingModel(
        id: bookingRef.id,
        requestId: requestId,
        offerId: offerId,
        farmerUid: 'farmer_demo',
        farmerName: 'Farmer',
        transporterUid: transporterUid,
        transporterName: transporterName,
        commodity: 'Agricultural Product',
        quantity: 1.0,
        unit: 'tonne',
        pickupLocation: 'Pickup Location',
        destinationLocation: 'Destination',
        agreedPrice: agreedPrice,
        status: 'confirmed',
        bookedAt: DateTime.now(),
      );
      await bookingRef.set(booking.toMap());

      await settlementRef.set({
        'id': settlementRef.id,
        'transporterUid': transporterUid,
        'tripTitle': 'Confirmed Booking: ${requestId.substring(0, 6).toUpperCase()}',
        'subtitle': 'Confirmed • Delivery Agreed',
        'amount': agreedPrice,
        'status': 'confirmed',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Firestore acceptOffer warning: $e');
    }
  }

  @override
  Future<void> rejectOffer({
    required String offerId,
    required String requestId,
  }) async {
    await _ensureAuth();

    // 1. Update local offers cache
    final offerIdx = _localOffersCache.indexWhere((o) => o.id == offerId);
    if (offerIdx != -1) {
      final o = _localOffersCache[offerIdx];
      _localOffersCache[offerIdx] = LogisticsOfferModel(
        id: o.id,
        requestId: o.requestId,
        transporterUid: o.transporterUid,
        transporterName: o.transporterName,
        transporterPhone: o.transporterPhone,
        transporterRating: o.transporterRating,
        offeredPrice: o.offeredPrice,
        distanceKm: o.distanceKm,
        message: o.message,
        status: 'rejected',
        createdAt: o.createdAt,
      );
    }

    try {
      final offerRef = _firestore.collection('logistics_offers').doc(offerId);
      await offerRef.set({
        'status': 'rejected',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore rejectOffer warning: $e');
    }
  }

  @override
  Future<void> directAcceptRequestByTransporter({
    required String requestId,
    required String transporterUid,
    required String transporterName,
    required double agreedPrice,
  }) async {
    await _ensureAuth();
    final reqIdx = _localRequestsCache.indexWhere((r) => r.id == requestId);
    if (reqIdx != -1) {
      final r = _localRequestsCache[reqIdx];
      _localRequestsCache[reqIdx] = DeliveryRequestModel(
        id: r.id,
        requesterUid: r.requesterUid,
        farmerName: r.farmerName,
        title: r.title,
        quantity: r.quantity,
        unit: r.unit,
        meta: r.meta,
        tag: r.tag,
        pickupLocation: r.pickupLocation,
        destinationLocation: r.destinationLocation,
        pickupLat: r.pickupLat,
        pickupLng: r.pickupLng,
        destLat: r.destLat,
        destLng: r.destLng,
        distanceKm: r.distanceKm,
        distanceText: r.distanceText,
        offerPrice: agreedPrice,
        priceLabel: r.priceLabel,
        pickupDate: r.pickupDate,
        instructions: r.instructions,
        status: 'confirmed',
        offersCount: r.offersCount,
        transporterUid: transporterUid,
        transporterName: transporterName,
        createdAt: r.createdAt,
      );
    }

    try {
      final requestRef = _firestore.collection('logistics_requests').doc(requestId);
      final bookingRef = _firestore.collection('logistics_bookings').doc();
      final settlementRef = _firestore.collection('logistics_settlements').doc();

      // Directly update original request document in Firestore to 'confirmed'
      await requestRef.set({
        'status': 'confirmed',
        'transporterUid': transporterUid,
        'transporterName': transporterName,
        'offerPrice': agreedPrice,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final booking = LogisticsBookingModel(
        id: bookingRef.id,
        requestId: requestId,
        offerId: 'direct',
        farmerUid: 'farmer_demo',
        farmerName: 'Farmer',
        transporterUid: transporterUid,
        transporterName: transporterName,
        commodity: 'Agricultural Product',
        quantity: 1.0,
        unit: 'tonne',
        pickupLocation: 'Pickup Location',
        destinationLocation: 'Destination',
        agreedPrice: agreedPrice,
        status: 'confirmed',
        bookedAt: DateTime.now(),
      );
      await bookingRef.set(booking.toMap());

      await settlementRef.set({
        'id': settlementRef.id,
        'transporterUid': transporterUid,
        'tripTitle': 'Confirmed Booking: ${requestId.substring(0, 6).toUpperCase()}',
        'subtitle': 'Confirmed • Delivery Agreed',
        'amount': agreedPrice,
        'status': 'confirmed',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Firestore directAcceptRequest warning: $e');
    }
  }

  @override
  Future<void> markDeliveryAsDone(String requestId) async {
    await _ensureAuth();

    // 1. Update local cache
    final reqIdx = _localRequestsCache.indexWhere((r) => r.id == requestId);
    if (reqIdx != -1) {
      final r = _localRequestsCache[reqIdx];
      _localRequestsCache[reqIdx] = DeliveryRequestModel(
        id: r.id,
        requesterUid: r.requesterUid,
        farmerName: r.farmerName,
        title: r.title,
        quantity: r.quantity,
        unit: r.unit,
        meta: r.meta,
        tag: r.tag,
        pickupLocation: r.pickupLocation,
        destinationLocation: r.destinationLocation,
        pickupLat: r.pickupLat,
        pickupLng: r.pickupLng,
        destLat: r.destLat,
        destLng: r.destLng,
        distanceKm: r.distanceKm,
        distanceText: r.distanceText,
        offerPrice: r.offerPrice,
        priceLabel: r.priceLabel,
        pickupDate: r.pickupDate,
        instructions: r.instructions,
        status: 'done',
        offersCount: r.offersCount,
        transporterUid: r.transporterUid,
        transporterName: r.transporterName,
        createdAt: r.createdAt,
        completedAt: DateTime.now(),
      );
    }

    try {
      // 2. Update same original Firestore request document
      final requestRef = _firestore.collection('logistics_requests').doc(requestId);
      await requestRef.set({
        'status': 'done',
        'completedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // 3. Update associated bookings
      final bookingsQuery = await _firestore
          .collection('logistics_bookings')
          .where('requestId', isEqualTo: requestId)
          .get();
      for (final doc in bookingsQuery.docs) {
        await doc.reference.set({
          'status': 'done',
          'completedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      // 4. Update associated settlements
      final settlementsQuery = await _firestore
          .collection('logistics_settlements')
          .where('requestId', isEqualTo: requestId)
          .get();
      for (final doc in settlementsQuery.docs) {
        await doc.reference.set({
          'status': 'done',
          'subtitle': 'Delivered & Marked as Done',
          'completedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Firestore markDeliveryAsDone warning: $e');
    }
  }

  @override
  Stream<List<LogisticsBookingModel>> streamTransporterBookings(String transporterUid) {
    return _firestore
        .collection('logistics_bookings')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => LogisticsBookingModel.fromMap(doc.data(), doc.id))
          .where((b) => b.transporterUid == transporterUid || transporterUid.isEmpty)
          .toList();
    });
  }
}
