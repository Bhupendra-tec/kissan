import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kissan/features/authentication/data/models/app_user_model.dart';
import 'package:kissan/features/farmer/models/market_price_model.dart';
import '../models/buyer_order_model.dart';
import 'buyer_dashboard_repository.dart';

class BuyerDashboardRepositoryImpl implements BuyerDashboardRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  BuyerDashboardRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Stream<AppUserModel?> streamProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return AppUserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  @override
  Stream<List<BuyerOrderModel>> streamBuyerOrders(String uid) {
    return _firestore
        .collection('orders')
        .where('buyerUid', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BuyerOrderModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  @override
  Stream<List<MarketPriceModel>> streamMarketPrices() {
    return _firestore
        .collection('market_prices')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MarketPriceModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  @override
  Stream<String?> streamBuyerTip() {
    return _firestore
        .collection('buyer_tips')
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            final data = snapshot.docs.first.data();
            return data['tip'] ?? data['content'] ?? data['message'];
          }
          return null;
        });
  }
}
