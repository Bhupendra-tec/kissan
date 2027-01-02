import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kissan/features/profile/farmer/model/farmer_profile_model.dart';
import 'package:kissan/features/add_product/model/product_model.dart';
import '../models/crop_model.dart';
import '../models/market_price_model.dart';
import '../models/agri_advisory_model.dart';
import 'farmer_dashboard_repository.dart';

class FarmerDashboardRepositoryImpl implements FarmerDashboardRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FarmerDashboardRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Stream<FarmerProfileModel?> streamProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return FarmerProfileModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  @override
  Stream<List<CropModel>> streamCrops(String uid) {
    return _firestore
        .collection('crops')
        .where('farmerUid', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => CropModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  @override
  Stream<List<ProductModel>> streamFarmerProducts(String uid) {
    return _firestore
        .collection('products')
        .where('sellerUid', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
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
  Stream<AgriAdvisoryModel?> streamLatestAdvisory() {
    return _firestore
        .collection('advisories')
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            return AgriAdvisoryModel.fromMap(
              snapshot.docs.first.data(),
              snapshot.docs.first.id,
            );
          }
          return null;
        });
  }
}
