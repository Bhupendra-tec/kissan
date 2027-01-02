========================================================================
KISSAN LOGISTICS MARKETPLACE SOURCE CODE EXPORT
========================================================================

Architecture: MVVM + Repository Pattern + Cloud Firestore
Framework: Flutter (Dart)

Key Implementation Highlights:
1. inDrive-Style Farmer-Driver Bidding Engine
2. Geospatial Haversine Matching (7 km -> 10 km -> 15 km Radius Search)
3. Atomic Driver Assignment via Firestore Transactions
4. Real-time Delivery Pipeline & Map Tracking Canvas
5. Integrated directly into FarmerDashboard & TransporterDashboardPage

Files Included:
lib/features/logistics/models/delivery_request_model.dart
lib/features/logistics/models/logistics_offer_model.dart
lib/features/logistics/models/logistics_location_model.dart
lib/features/logistics/models/delivery_tracking_model.dart
lib/features/logistics/models/in_app_notification_model.dart
lib/features/logistics/repository/logistics_marketplace_repository.dart
lib/features/logistics/repository/logistics_marketplace_repository_impl.dart
lib/features/logistics/services/geospatial_matching_service.dart
lib/features/logistics/services/logistics_notification_service.dart
lib/features/logistics/viewmodel/logistics_marketplace_viewmodel.dart
lib/features/logistics/widgets/request_logistics_modal.dart
lib/features/logistics/widgets/received_offers_dialog.dart
lib/features/logistics/widgets/live_tracking_dialog.dart
lib/features/farmer/screen/make_dashboard/farmer_dashboard.dart
lib/features/logistics/screens/permanent_logistics_dashboard.dart
