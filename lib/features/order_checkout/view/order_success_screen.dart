// Path: lib/features/order_checkout/view/order_success_screen.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - View Layer)
// Description: Order confirmation and receipt tracking screen shown after successfully placing an order.

import 'package:flutter/material.dart';
import '../../kyc/shared/theme/kyc_theme.dart';
import '../../kyc/shared/widgets/kyc_button.dart';

/// Order Success & Confirmation Screen
class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final String produceName;
  final double totalAmount;
  final String deliveryAddress;
  final String deliveryWindow;

  const OrderSuccessScreen({
    super.key,
    required this.orderId,
    required this.produceName,
    required this.totalAmount,
    required this.deliveryAddress,
    required this.deliveryWindow,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KYCDashboardTheme.lightBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 64,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Order Placed Successfully!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: KYCDashboardTheme.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your order has been recorded and transmitted to the seller for fulfillment.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: KYCDashboardTheme.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),

              // Order Summary Receipt Container
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: KYCDashboardTheme.borderLight),
                ),
                child: Column(
                  children: [
                    _buildRow('Order Reference #', orderId),
                    const Divider(height: 20, color: KYCDashboardTheme.borderLight),
                    _buildRow('Item Ordered', produceName),
                    const Divider(height: 20, color: KYCDashboardTheme.borderLight),
                    _buildRow('Total Paid', 'Rs. ${totalAmount.toStringAsFixed(0)}'),
                    const Divider(height: 20, color: KYCDashboardTheme.borderLight),
                    _buildRow('Delivery Destination', deliveryAddress),
                    const Divider(height: 20, color: KYCDashboardTheme.borderLight),
                    _buildRow('Delivery Window', deliveryWindow),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              KYCPrimaryButton(
                label: 'Back to Marketplace',
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: KYCDashboardTheme.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: KYCDashboardTheme.textDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
