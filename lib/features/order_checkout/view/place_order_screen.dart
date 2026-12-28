// Path: lib/features/order_checkout/view/place_order_screen.dart
// Feature: Order Checkout & Price Recommendation (MVVM Pattern - View Layer)
// Description: Place Order Checkout screen with stock validation, price recommendation card, and delivery form.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../kyc/shared/theme/kyc_theme.dart';
import '../../kyc/shared/widgets/kyc_button.dart';
import '../../market/models/produce_model.dart';
import '../viewmodel/order_checkout_viewmodel.dart';
import '../viewmodel/price_recommendation_viewmodel.dart';
import 'checkout_delivery_form_views.dart';
import 'checkout_summary_card.dart';
import 'order_success_screen.dart';
import 'price_recommendation_card.dart';

/// Complete Place Order Checkout Screen entry point.
class PlaceOrderScreen extends StatefulWidget {
  final ProduceItem produceItem;

  const PlaceOrderScreen({
    super.key,
    required this.produceItem,
  });

  @override
  State<PlaceOrderScreen> createState() => _PlaceOrderScreenState();
}

class _PlaceOrderScreenState extends State<PlaceOrderScreen> {
  final TextEditingController _addressCtrl = TextEditingController(text: 'Budhanilkantha, Kathmandu');
  final TextEditingController _phoneCtrl = TextEditingController(text: '9841234567');

  @override
  void dispose() {
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleConfirmOrder(OrderCheckoutViewModel checkoutVM) async {
    checkoutVM.setDeliveryAddress(_addressCtrl.text);
    checkoutVM.setContactPhone(_phoneCtrl.text);

    final success = await checkoutVM.placeOrder(
      produceId: widget.produceItem.name.toLowerCase().replaceAll(' ', '_'),
      produceName: widget.produceItem.name,
      category: widget.produceItem.category.label,
      unitPrice: widget.produceItem.price.toDouble(),
      unit: widget.produceItem.unit,
      imagePath: widget.produceItem.imagePath,
      sellerName: widget.produceItem.seller,
      sellerUid: 'usr_seller_${widget.produceItem.seller.toLowerCase().replaceAll(' ', '_')}',
      buyerName: 'Srijana Karki',
    );

    if (mounted) {
      if (success && checkoutVM.placedOrderId != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OrderSuccessScreen(
              orderId: checkoutVM.placedOrderId!,
              produceName: widget.produceItem.name,
              totalAmount: (widget.produceItem.price * checkoutVM.quantity) + checkoutVM.deliveryFee,
              deliveryAddress: checkoutVM.deliveryAddress,
              deliveryWindow: checkoutVM.selectedDeliveryWindow,
            ),
          ),
        );
      } else if (checkoutVM.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(checkoutVM.errorMessage!),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OrderCheckoutViewModel()),
        ChangeNotifierProvider(
          create: (_) => PriceRecommendationViewModel()
            ..fetchPriceRecommendation(
              produceName: widget.produceItem.name,
              category: widget.produceItem.category.label,
              unit: widget.produceItem.unit,
              currentPrice: widget.produceItem.price.toDouble(),
            ),
        ),
      ],
      child: Scaffold(
        backgroundColor: KYCDashboardTheme.lightBg,
        body: SafeArea(
          child: Column(
            children: [
              // Top Header Banner
              Container(
                padding: const EdgeInsets.only(left: 12, right: 16, top: 12, bottom: 20),
                decoration: const BoxDecoration(
                  color: KYCDashboardTheme.primaryBlue,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Place Order Checkout',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Complete transaction & delivery details',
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
                        Icons.shopping_cart_checkout,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),

              // Form Body
              Expanded(
                child: Consumer2<OrderCheckoutViewModel, PriceRecommendationViewModel>(
                  builder: (context, checkoutVM, priceVM, child) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Price Recommendation Card
                          if (priceVM.recommendation != null)
                            PriceRecommendationCard(
                              recommendation: priceVM.recommendation!,
                            ),

                          // Checkout Order Summary Card
                          CheckoutSummaryCard(
                            produceName: widget.produceItem.name,
                            category: widget.produceItem.category.label,
                            unitPrice: widget.produceItem.price.toDouble(),
                            unit: widget.produceItem.unit,
                            imagePath: widget.produceItem.imagePath,
                            sellerName: widget.produceItem.seller,
                            quantity: checkoutVM.quantity,
                            deliveryFee: checkoutVM.deliveryFee,
                            onIncrement: () => checkoutVM.incrementQuantity(),
                            onDecrement: () => checkoutVM.decrementQuantity(),
                          ),

                          // Delivery Form Section
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: KYCDashboardTheme.borderLight),
                            ),
                            child: Column(
                              children: [
                                CheckoutDeliveryFormViews(
                                  addressCtrl: _addressCtrl,
                                  phoneCtrl: _phoneCtrl,
                                  selectedDeliveryWindow: checkoutVM.selectedDeliveryWindow,
                                  onWindowChanged: (val) {
                                    if (val != null) checkoutVM.setDeliveryWindow(val);
                                  },
                                ),
                                const SizedBox(height: 12),
                                checkoutVM.isLoading
                                    ? const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(12.0),
                                          child: CircularProgressIndicator(
                                            color: KYCDashboardTheme.primaryBlue,
                                          ),
                                        ),
                                      )
                                    : KYCPrimaryButton(
                                        label: 'Confirm & Place Order',
                                        onPressed: () => _handleConfirmOrder(checkoutVM),
                                      ),
                              ],
                            ),
                          ),
                        ],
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
