import '../model/product_model.dart';

/// Abstract contract for adding agricultural products to the database.
abstract class AddProductRepository {
  /// Gets current authenticated user UID
  String? get currentUid;

  /// Saves a product to the database and returns the generated product ID.
  Future<String> addProduct(ProductModel product);
}
