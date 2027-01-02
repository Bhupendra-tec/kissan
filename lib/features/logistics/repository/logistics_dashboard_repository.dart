import 'package:kissan/features/profile/logistics/model/logistics_profile_model.dart';
import '../models/delivery_request_model.dart';
import '../models/logistics_settlement_model.dart';

abstract class LogisticsDashboardRepository {
  String? get currentUid;

  Stream<LogisticsProfileModel?> streamProfile(String uid);

  Stream<List<DeliveryRequestModel>> streamAvailableBids();

  Stream<DeliveryRequestModel?> streamActiveMission(String uid);

  Stream<List<LogisticsSettlementModel>> streamSettlements(String uid);
}
