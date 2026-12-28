// Path: lib/features/order_checkout/view/checkout_summary_card.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - View Layer)
// Description: Summary card displaying produce line item, quantity stepper, subtotal, and total price breakdown.

import 'dart:io';
import 'package:flutter/material.dart';
import '../../kyc/shared/theme/kyc_theme.dart';

/// Checkout Summary Card displaying item preview, quantity stepper, and price breakdown.
class CheckoutSummaryCard extends StatelessWidget {
  final String produceName;
  final String category;
  final double unitPrice;
  final String unit;
  final String imagePath;
  final String sellerName;
  final int quantity;
  final double deliveryFee;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const CheckoutSummaryCard({
    super.key,
    required this.produceName,
    required this.category,
    required this.unitPrice,
    required this.unit,
    required this.imagePath,
    required this.sellerName,
    required this.quantity,
    required this.deliveryFee,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = unitPrice * quantity;
    final grandTotal = subtotal + deliveryFee;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KYCDashboardTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Product Image Box
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: _buildImageWidget(imagePath),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produceName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: KYCDashboardTheme.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Seller: $sellerName',
                      style: const TextStyle(
                        fontSize: 12,
                        color: KYCDashboardTheme.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rs. ${unitPrice.toStringAsFixed(0)} / $unit',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: KYCDashboardTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              // Quantity Stepper
              Container(
                decoration: BoxDecoration(
                  color: KYCDashboardTheme.lightBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: KYCDashboardTheme.borderLight),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 16),
                      onPressed: onDecrement,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                    ),
                    Text(
                      '$quantity',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: KYCDashboardTheme.textDark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 16),
                      onPressed: onIncrement,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: KYCDashboardTheme.borderLight),
          const SizedBox(height: 12),
          _buildRow('Subtotal ($quantity $unit)', 'Rs. ${subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _buildRow('Delivery Fee', 'Rs. ${deliveryFee.toStringAsFixed(0)}'),
          const SizedBox(height: 10),
          const Divider(height: 1, color: KYCDashboardTheme.borderLight),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grand Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: KYCDashboardTheme.textDark,
                ),
              ),
              Text(
                'Rs. ${grandTotal.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: KYCDashboardTheme.primaryBlue,
                ),
              ),
            ],
          ),
        ],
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
            fontSize: 13,
            color: KYCDashboardTheme.textMuted,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: KYCDashboardTheme.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildImageWidget(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: BoxFit.cover);
    } else if (path.isNotEmpty && File(path).existsSync()) {
      return Image.file(File(path), fit: BoxFit.cover);
    }
    return Container(
      color: KYCDashboardTheme.alertGreenBg,
      child: const Icon(Icons.eco, color: KYCDashboardTheme.primaryBlue),
    );
  }
}
