// Path: lib/features/add_product/repository/add_product_repository.dart
// Feature: Add Product (MVVM Pattern - Repository Abstract Interface)
// Description: Defines abstract contract for verifying farmer role and adding products to database.

import '../model/product_model.dart';

/// Abstract Repository declaring the contract for adding products & role verification.
abstract class AddProductRepository {
  /// Returns the current authenticated user's UID.
  String? get currentUid;

  /// Verifies whether the currently authenticated user has the 'farmer' role in the backend database.
  Future<bool> isCurrentUserFarmer();

  /// Saves a product to Cloud Firestore database and returns the generated product ID.
  Future<String> addProduct(ProductModel product);
}
