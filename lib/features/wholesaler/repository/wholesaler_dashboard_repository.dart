import '../model/wholesaler_profile_model.dart';
import '../model/wholesaler_rfq_model.dart';
import '../model/wholesaler_contract_model.dart';
import '../model/wholesaler_negotiation_model.dart';
import '../model/stock_movement_model.dart';

abstract class WholesalerDashboardRepository {
  String? get currentUid;

  Stream<WholesalerProfileModel?> streamProfile(String uid);

  Stream<List<WholesalerRfqModel>> streamActiveRfqs(String uid);

  Stream<List<WholesalerNegotiationModel>> streamNegotiations(String uid);

  Stream<List<WholesalerContractModel>> streamContracts(String uid);

  Stream<List<StockMovementModel>> streamRecentTransactions(String uid);
}
