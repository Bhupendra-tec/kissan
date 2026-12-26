
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../core/repositories/media_repository.dart';
import '../../../core/repositories/media_repository_impl.dart';
import '../model/product_model.dart';
import '../repository/add_product_repository.dart';
import '../repository/add_product_repository_impl.dart';

/// ViewModel managing state, validation, and product submission.
class AddProductViewModel extends ChangeNotifier {
  final AddProductRepository _repository;
  final MediaRepository _mediaRepository;

  bool _isLoading = false;
  bool _isSuccess = false;
  String? _errorMessage;

  String _selectedCategory = 'Vegetables';
  String _selectedUnit = 'kg';
  bool _isOrganic = false;
  String? _selectedImagePath;
  String? _cloudinaryImageUrl;

  static const List<String> categories = [
    'Vegetables',
    'Fruits',
    'Leafy Greens',
    'Grains & Cereals',
    'Dairy & Poultry',
    'Farm Supplies',
  ];

  static const List<String> units = [
    'kg',
    'bundle',
    'piece',
    'quintal',
    'liter',
    'ton',
  ];

  AddProductViewModel({
    AddProductRepository? repository,
    MediaRepository? mediaRepository,
  })  : _repository = repository ?? AddProductRepositoryImpl(),
        _mediaRepository = mediaRepository ?? MediaRepositoryImpl();

  bool get isLoading => _isLoading;
  bool get isSuccess => _isSuccess;
  String? get errorMessage => _errorMessage;

  String get selectedCategory => _selectedCategory;
  String get selectedUnit => _selectedUnit;
  bool get isOrganic => _isOrganic;
  String? get selectedImagePath => _selectedImagePath;
  String? get cloudinaryImageUrl => _cloudinaryImageUrl;

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setUnit(String unit) {
    _selectedUnit = unit;
    notifyListeners();
  }

  void setOrganic(bool value) {
    _isOrganic = value;
    notifyListeners();
  }

  void setImagePath(String? path) {
    _selectedImagePath = path;
    _cloudinaryImageUrl = null;
    notifyListeners();
  }

  /// Uploads the selected image to Cloudinary.
  Future<String?> uploadSelectedImage({String? folder}) async {
    if (_selectedImagePath == null || _selectedImagePath!.isEmpty) {
      return null;
    }

    return await _mediaRepository.uploadImage(
      file: File(_selectedImagePath!),
      folder: folder ?? 'kisan/products',
    );
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void resetForm() {
    _isLoading = false;
    _isSuccess = false;
    _errorMessage = null;
    _selectedCategory = 'Vegetables';
    _selectedUnit = 'kg';
    _isOrganic = false;
    _selectedImagePath = null;
    _cloudinaryImageUrl = null;
    notifyListeners();
  }

  /// Checks whether the current user has the Farmer role.
  Future<bool> verifyFarmerRole() async {
    return await _repository.isCurrentUserFarmer();
  }

  /// Validates input, uploads the image, and saves the product.
  Future<bool> submitProduct({
    required String name,
    required String priceText,
    required String availableQty,
    required String location,
    required String sellerName,
    required String description,
  }) async {
    // 1. Validate inputs.
    if (name.trim().isEmpty) {
      _errorMessage = 'Please enter product name.';
      notifyListeners();
      return false;
    }

    final doublePrice = double.tryParse(priceText.trim());

    if (doublePrice == null || doublePrice <= 0) {
      _errorMessage = 'Please enter a valid price greater than 0.';
      notifyListeners();
      return false;
    }

    if (availableQty.trim().isEmpty) {
      _errorMessage = 'Please enter available quantity.';
      notifyListeners();
      return false;
    }

    if (location.trim().isEmpty) {
      _errorMessage = 'Please enter farm location.';
      notifyListeners();
      return false;
    }

    // 2. Start submission.
    _isLoading = true;
    _isSuccess = false;
    _errorMessage = null;
    notifyListeners();

    try {
      // 3. Upload image to Cloudinary if selected.
      String? imageUrl;

      if (_selectedImagePath != null &&
          _selectedImagePath!.isNotEmpty) {
        imageUrl = await _mediaRepository.uploadImage(
          file: File(_selectedImagePath!),
          folder: 'kisan/products',
        );

        _cloudinaryImageUrl = imageUrl;
      }

      // 4. Create product.
      final uid = _repository.currentUid ?? 'usr_anonymous';

      final product = ProductModel(
        id: '',
        name: name.trim(),
        category: _selectedCategory,
        price: doublePrice,
        unit: _selectedUnit,
        availableQty: availableQty.trim(),
        location: location.trim(),
        sellerName: sellerName.trim().isEmpty
            ? 'Thapa Krishi Farm'
            : sellerName.trim(),
        sellerUid: uid,
        description: description.trim(),
        isOrganic: _isOrganic,
        imagePath: imageUrl ?? _cloudinaryImageUrl,
        createdAt: DateTime.now(),
      );

      final productId = await _repository.addProduct(product);

      debugPrint('Product added successfully with ID: $productId');

      _isLoading = false;
      _isSuccess = true;
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to add product: ${e.toString()}';
      notifyListeners();

      return false;
    }
  }
}
