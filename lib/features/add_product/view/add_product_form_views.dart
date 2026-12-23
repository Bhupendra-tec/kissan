// Path: lib/features/add_product/view/add_product_form_views.dart
// Feature: Add Product (MVVM Pattern - View Layer Reusable Form Sections)
// Description: Contains reusable form UI components matching team KYCDashboardTheme design system tokens.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../kyc/shared/theme/kyc_theme.dart';

/// Top Curved Green Header Banner for Add Product Screen
class AddProductHeader extends StatelessWidget {
  final VoidCallback onBackPressed;

  const AddProductHeader({
    super.key,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 16, top: 12, bottom: 20),
      decoration: const BoxDecoration(
        color: KYCDashboardTheme.primaryBlue,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackPressed,
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Add Your Product',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Publish harvest details directly to Kissan database',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add_shopping_cart,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

/// Organic Certification Toggle Card Widget
class OrganicToggleSection extends StatelessWidget {
  final bool isOrganic;
  final ValueChanged<bool> onChanged;

  const OrganicToggleSection({
    super.key,
    required this.isOrganic,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KYCDashboardTheme.lightBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KYCDashboardTheme.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: KYCDashboardTheme.primaryBlue.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco,
              color: KYCDashboardTheme.primaryBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Organic Certified Produce',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: KYCDashboardTheme.textDark,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Mark if grown naturally without chemical pesticides',
                  style: TextStyle(
                    fontSize: 11,
                    color: KYCDashboardTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isOrganic,
            activeTrackColor: KYCDashboardTheme.primaryBlue.withValues(alpha: 0.3),
            activeThumbColor: KYCDashboardTheme.primaryBlue,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// Product Photo Upload Box Widget with ImagePicker support
class ProductImagePickerBox extends StatelessWidget {
  final String? imagePath;
  final ValueChanged<String?> onImagePicked;

  const ProductImagePickerBox({
    super.key,
    this.imagePath,
    required this.onImagePicked,
  });

  Future<void> _pickImage(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );
      if (file != null) {
        onImagePicked(file.path);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick photo: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null &&
        imagePath!.isNotEmpty &&
        File(imagePath!).existsSync();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Product Photo',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: KYCDashboardTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _pickImage(context),
            child: Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: KYCDashboardTheme.lightBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: KYCDashboardTheme.borderLight,
                  style: BorderStyle.solid,
                ),
              ),
              child: hasImage
                  ? Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(
                            File(imagePath!),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 140,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () => onImagePicked(null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.add_a_photo_outlined,
                          size: 32,
                          color: KYCDashboardTheme.primaryBlue,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tap to add harvest photo from gallery',
                          style: TextStyle(
                            fontSize: 12,
                            color: KYCDashboardTheme.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
