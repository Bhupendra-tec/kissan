import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kissan/features/profile/logistics/model/logistics_profile_model.dart';
import '../models/delivery_request_model.dart';
import '../models/logistics_settlement_model.dart';
import 'logistics_dashboard_repository.dart';

class LogisticsDashboardRepositoryImpl implements LogisticsDashboardRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  LogisticsDashboardRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Stream<LogisticsProfileModel?> streamProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return LogisticsProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  @override
  Stream<List<DeliveryRequestModel>> streamAvailableBids() {
    return _firestore
        .collection('logistics_requests')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => DeliveryRequestModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Stream<DeliveryRequestModel?> streamActiveMission(String uid) {
    return _firestore
        .collection('logistics_requests')
        .where('transporterUid', isEqualTo: uid)
        .where('status', isEqualTo: 'in_transit')
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return DeliveryRequestModel.fromMap(
          snapshot.docs.first.data(),
          snapshot.docs.first.id,
        );
      }
      return null;
    });
  }

  @override
  Stream<List<LogisticsSettlementModel>> streamSettlements(String uid) {
    return _firestore
        .collection('logistics_settlements')
        .where('transporterUid', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => LogisticsSettlementModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }
}
