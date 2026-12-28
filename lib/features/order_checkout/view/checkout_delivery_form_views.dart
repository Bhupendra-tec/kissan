// Path: lib/features/order_checkout/view/checkout_delivery_form_views.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - View Layer)
// Description: Reusable delivery details form widgets capturing delivery address, phone, & drop-off time window.

import 'package:flutter/material.dart';
import '../../kyc/shared/theme/kyc_theme.dart';
import '../../kyc/shared/widgets/kyc_dropdown.dart';
import '../../kyc/shared/widgets/kyc_text_field.dart';
import '../viewmodel/order_checkout_viewmodel.dart';

/// Delivery Details Form Section for Checkout
class CheckoutDeliveryFormViews extends StatelessWidget {
  final TextEditingController addressCtrl;
  final TextEditingController phoneCtrl;
  final String selectedDeliveryWindow;
  final ValueChanged<String?> onWindowChanged;

  const CheckoutDeliveryFormViews({
    super.key,
    required this.addressCtrl,
    required this.phoneCtrl,
    required this.selectedDeliveryWindow,
    required this.onWindowChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delivery & Contact Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: KYCDashboardTheme.textDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Specify your receiving address and preferred delivery window.',
          style: TextStyle(
            fontSize: 12,
            color: KYCDashboardTheme.textMuted,
          ),
        ),
        const SizedBox(height: 16),
        KYCOutlinedTextField(
          label: 'Delivery Address',
          hintText: 'e.g. Budhanilkantha, Kathmandu',
          icon: Icons.location_on_outlined,
          controller: addressCtrl,
        ),
        KYCOutlinedTextField(
          label: 'Contact Phone Number',
          hintText: 'e.g. 9841234567',
          icon: Icons.phone_outlined,
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
        ),
        KYCReusableDropdown<String>(
          label: 'Preferred Delivery Window',
          icon: Icons.access_time_outlined,
          selectedValue: selectedDeliveryWindow,
          items: OrderCheckoutViewModel.deliveryWindows.map((win) {
            return DropdownMenuItem<String>(
              value: win,
              child: Text(
                win,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }).toList(),
          onChanged: onWindowChanged,
        ),
      ],
    );
  }
}
