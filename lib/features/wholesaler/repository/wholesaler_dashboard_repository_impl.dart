import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/wholesaler_profile_model.dart';
import '../model/wholesaler_rfq_model.dart';
import '../model/wholesaler_contract_model.dart';
import '../model/wholesaler_negotiation_model.dart';
import '../model/stock_movement_model.dart';
import 'wholesaler_dashboard_repository.dart';

class WholesalerDashboardRepositoryImpl implements WholesalerDashboardRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  WholesalerDashboardRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Stream<WholesalerProfileModel?> streamProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return WholesalerProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  @override
  Stream<List<WholesalerRfqModel>> streamActiveRfqs(String uid) {
    return _firestore
        .collection('rfqs')
        .where('wholesalerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => WholesalerRfqModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  @override
  Stream<List<WholesalerNegotiationModel>> streamNegotiations(String uid) {
    return _firestore
        .collection('negotiations')
        .where('wholesalerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => WholesalerNegotiationModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  @override
  Stream<List<WholesalerContractModel>> streamContracts(String uid) {
    return _firestore
        .collection('contracts')
        .where('wholesalerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => WholesalerContractModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  @override
  Stream<List<StockMovementModel>> streamRecentTransactions(String uid) {
    return _firestore
        .collection('stock_movements')
        .where('wholesalerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => StockMovementModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }
}
