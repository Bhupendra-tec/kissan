import 'package:kissan/features/authentication/data/models/app_user_model.dart';
import 'package:kissan/features/farmer/models/market_price_model.dart';
import '../models/buyer_order_model.dart';

abstract class BuyerDashboardRepository {
  String? get currentUid;

  Stream<AppUserModel?> streamProfile(String uid);

  Stream<List<BuyerOrderModel>> streamBuyerOrders(String uid);

  Stream<List<MarketPriceModel>> streamMarketPrices();

  Stream<String?> streamBuyerTip();
}
