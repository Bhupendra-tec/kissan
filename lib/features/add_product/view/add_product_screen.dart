// Path: lib/features/add_product/view/add_product_screen.dart
// Feature: Add Product (MVVM Pattern - Main Entry Screen)
// Description: Main Add Your Product screen wired to AddProductViewModel with input validation and database submission.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/repositories/media_repository_impl.dart';

import '../../kyc/shared/theme/kyc_theme.dart';
import '../../kyc/shared/widgets/kyc_button.dart';
import '../../kyc/shared/widgets/kyc_dropdown.dart';
import '../../kyc/shared/widgets/kyc_text_field.dart';
import '../viewmodel/add_product_viewmodel.dart';
import 'add_product_form_views.dart';

/// Add Your Product Screen entry point for verified Farmers creating produce listings.
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController();
  final TextEditingController _locationCtrl = TextEditingController(
    text: 'Bhaktapur, Nepal',
  );
  final TextEditingController _sellerCtrl = TextEditingController(
    text: 'Thapa Krishi Farm',
  );
  final TextEditingController _descCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    _locationCtrl.dispose();
    _sellerCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(AddProductViewModel viewModel) async {
    final success = await viewModel.submitProduct(
      name: _nameCtrl.text,
      priceText: _priceCtrl.text,
      availableQty: _qtyCtrl.text,
      location: _locationCtrl.text,
      sellerName: _sellerCtrl.text,
      description: _descCtrl.text,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product successfully added to Kissan database & published!'),
            backgroundColor: KYCDashboardTheme.primaryBlue,
            duration: Duration(seconds: 3),
          ),
        );
        viewModel.resetForm();
        _nameCtrl.clear();
        _priceCtrl.clear();
        _qtyCtrl.clear();
        _descCtrl.clear();

        if (Navigator.canPop(context)) {
          Navigator.pop(context, true);
        }
      } else if (viewModel.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.errorMessage!),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AddProductViewModel>(
      create: (_) => AddProductViewModel(
        mediaRepository: MediaRepositoryImpl(),
      ),
      child: Scaffold(
        backgroundColor: KYCDashboardTheme.lightBg,
        body: SafeArea(
          child: Column(
            children: [
              // Top Header Banner
              AddProductHeader(
                onBackPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
              ),

              // Form Body Container
              Expanded(
                child: Consumer<AddProductViewModel>(
                  builder: (context, viewModel, child) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: KYCDashboardTheme.borderLight,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Product Information',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: KYCDashboardTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Fill in produce details to save directly into the Kissan database.',
                              style: TextStyle(
                                fontSize: 12,
                                color: KYCDashboardTheme.textMuted,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Product Name
                            KYCOutlinedTextField(
                              label: 'Product Name',
                              hintText: 'e.g. Fresh Organic Tomatoes',
                              icon: Icons.eco_outlined,
                              controller: _nameCtrl,
                            ),

                            // Category Dropdown
                            KYCReusableDropdown<String>(
                              label: 'Category',
                              icon: Icons.category_outlined,
                              selectedValue: viewModel.selectedCategory,
                              items: AddProductViewModel.categories.map((cat) {
                                return DropdownMenuItem<String>(
                                  value: cat,
                                  child: Text(
                                    cat,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) viewModel.setCategory(val);
                              },
                            ),

                            // Price & Unit Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: KYCOutlinedTextField(
                                    label: 'Price (NPR)',
                                    hintText: 'e.g. 120',
                                    icon: Icons.payments_outlined,
                                    controller: _priceCtrl,
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: KYCReusableDropdown<String>(
                                    label: 'Unit',
                                    icon: Icons.straighten_outlined,
                                    selectedValue: viewModel.selectedUnit,
                                    items: AddProductViewModel.units.map((u) {
                                      return DropdownMenuItem<String>(
                                        value: u,
                                        child: Text(
                                          u,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) viewModel.setUnit(val);
                                    },
                                  ),
                                ),
                              ],
                            ),

                            // Available Quantity
                            KYCOutlinedTextField(
                              label: 'Available Quantity',
                              hintText: 'e.g. 150 kg available',
                              icon: Icons.inventory_2_outlined,
                              controller: _qtyCtrl,
                            ),

                            // Farm Location
                            KYCOutlinedTextField(
                              label: 'Farm Location',
                              hintText: 'e.g. Kavre, Bagmati',
                              icon: Icons.location_on_outlined,
                              controller: _locationCtrl,
                            ),

                            // Seller / Farm Name
                            KYCOutlinedTextField(
                              label: 'Seller / Farm Name',
                              hintText: 'e.g. Thapa Krishi Farm',
                              icon: Icons.business_outlined,
                              controller: _sellerCtrl,
                            ),

                            // Organic Toggle Section
                            OrganicToggleSection(
                              isOrganic: viewModel.isOrganic,
                              onChanged: (val) => viewModel.setOrganic(val),
                            ),

                            // Image Attachment Box
                            ProductImagePickerBox(
                              imagePath: viewModel.selectedImagePath,
                              onImagePicked: (path) =>
                                  viewModel.setImagePath(path),
                            ),

                            // Description
                            KYCOutlinedTextField(
                              label: 'Description (Optional)',
                              hintText: 'Add details about harvest freshness, quality grade...',
                              icon: Icons.description_outlined,
                              controller: _descCtrl,
                            ),

                            const SizedBox(height: 12),

                            // Submit Button
                            viewModel.isLoading
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(12.0),
                                      child: CircularProgressIndicator(
                                        color: KYCDashboardTheme.primaryBlue,
                                      ),
                                    ),
                                  )
                                : KYCPrimaryButton(
                                    label: 'Add Product to Database',
                                    onPressed: () => _handleSubmit(viewModel),
                                  ),

                            const SizedBox(height: 12),
                            const Center(
                              child: Text(
                                'Data will be saved directly into the Kissan database.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: KYCDashboardTheme.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
