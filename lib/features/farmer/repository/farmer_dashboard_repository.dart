import 'package:kissan/features/profile/farmer/model/farmer_profile_model.dart';
import 'package:kissan/features/add_product/model/product_model.dart';
import '../models/crop_model.dart';
import '../models/market_price_model.dart';
import '../models/agri_advisory_model.dart';

abstract class FarmerDashboardRepository {
  String? get currentUid;

  Stream<FarmerProfileModel?> streamProfile(String uid);

  Stream<List<CropModel>> streamCrops(String uid);

  Stream<List<ProductModel>> streamFarmerProducts(String uid);

  Stream<List<MarketPriceModel>> streamMarketPrices();

  Stream<AgriAdvisoryModel?> streamLatestAdvisory();
}
