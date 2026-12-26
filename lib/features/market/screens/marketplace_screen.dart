// Path: lib/features/market/screens/marketplace_screen.dart
//
// Kisan Marketplace screen with dynamic Cloud Firestore backend integration.
//
// Features:
//   1. Fixed top section  – heading, search bar, location, icons.
//   2. Scrollable middle  – category nav, featured harvest, farmer promo banner, available produce grid.
//   3. Dynamic Firestore fetch – retrieves farmer-uploaded products from collection 'products' and merges with catalogue.
//   4. Preserves 100% of existing card UI, grid layout, colors, details, and Add to Cart system.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../add_product/model/product_model.dart';
import '../models/produce_model.dart';

const _kPrimaryGreen = Color(0xFF15963F);
const _kPrimaryDark = Color(0xFF0E6E2E);
const _kSoftGreen = Color(0xFFDDF3E3);
const _kPageBg = Color(0xFFF5F7F6);
const _kTextDark = Color(0xFF1A1A1A);
const _kTextMuted = Color(0xFF7A8A80);
const _kCardBorder = Color(0xFFE6ECE8);

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _searchCtrl = TextEditingController();
  ProduceCategory _category = ProduceCategory.all;
  String _query = '';
  int _cartCount = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _addToCart(ProduceItem item) {
    setState(() => _cartCount++);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.name} added to cart'),
          backgroundColor: _kPrimaryGreen,
          duration: const Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  List<ProduceItem> _filterItems(List<ProduceItem> items) {
    List<ProduceItem> categoryFiltered = items;
    if (_category != ProduceCategory.all) {
      categoryFiltered = items.where((item) => item.category == _category).toList();
    }

    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return categoryFiltered;
    return categoryFiltered
        .where((item) => item.name.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. FIXED TOP SECTION
        _MarketplaceTopBar(
          searchCtrl: _searchCtrl,
          cartCount: _cartCount,
          onQueryChanged: (value) => setState(() => _query = value),
          onLocationTap: () {},
          onNotificationTap: () {},
          onCartTap: () {},
        ),

        // 2. SCROLLABLE MIDDLE SECTION WITH DYNAMIC FIRESTORE FETCH
        Expanded(
          child: Container(
            color: _kPageBg,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('products').snapshots(),
              builder: (context, snapshot) {
                // Parse dynamic farmer products from Firestore
                List<ProduceItem> dynamicFarmerProducts = [];
                if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                  for (final doc in snapshot.data!.docs) {
                    try {
                      final data = doc.data() as Map<String, dynamic>;
                      final product = ProductModel.fromMap(data, doc.id);
                      dynamicFarmerProducts.add(product.toProduceItem());
                    } catch (_) {}
                  }
                }
                // Merge dynamic farmer products with catalogue
                final allCombinedItems = [
                  ...dynamicFarmerProducts,
                  ...ProduceCatalogue.items,
                ];

                final filteredAvailable = _filterItems(allCombinedItems);

                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // A. Horizontal category navigation
                      _CategoryBar(
                        selected: _category,
                        onSelected: (category) =>
                            setState(() => _category = category),
                      ),

                      // B. Today's Featured Harvest
                      const _SectionHeader(
                        title: "Today's Featured Harvest",
                        trailing: 'Fresh picks',
                      ),
                      _FeaturedHarvest(
                        items: [
                          ...dynamicFarmerProducts.where((e) => e.organic),
                          ...ProduceCatalogue.featured,
                        ],
                        onAddToCart: _addToCart,
                      ),

                      const SizedBox(height: 20),

                      // C. Farmer promotional section
                      const _FarmerPromoBanner(),

                      const SizedBox(height: 20),

                      // D. Available Produce
                      _SectionHeader(
                        title: 'Available Produce',
                        trailing: '${filteredAvailable.length} items',
                      ),
                      _AvailableGrid(
                        items: filteredAvailable,
                        onAddToCart: _addToCart,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),

        // 3. FIXED BOTTOM NAV is rendered by MainNavigationScreen.
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/* Shared: produce photograph with a safe fallback                     */
/* ------------------------------------------------------------------ */

class _ProduceImage extends StatelessWidget {
  const _ProduceImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        cacheWidth: 500,
        errorBuilder: (context, error, stack) => _fallbackBox(),
      );
    }

    return Image.network(
      path,
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (context, error, stack) => _fallbackBox(),
    );
  }

  Widget _fallbackBox() {
    return Container(
      color: _kSoftGreen,
      alignment: Alignment.center,
      child: const Icon(
        Icons.eco_outlined,
        color: _kPrimaryGreen,
        size: 32,
      ),
    );
  }
}

class _OrganicTag extends StatelessWidget {
  const _OrganicTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: _kPrimaryGreen,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        'ORGANIC',
        style: TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* 1. FIXED TOP SECTION                                                */
/* ------------------------------------------------------------------ */

class _MarketplaceTopBar extends StatelessWidget {
  const _MarketplaceTopBar({
    required this.searchCtrl,
    required this.cartCount,
    required this.onQueryChanged,
    required this.onLocationTap,
    required this.onNotificationTap,
    required this.onCartTap,
  });

  final TextEditingController searchCtrl;
  final int cartCount;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onLocationTap;
  final VoidCallback onNotificationTap;
  final VoidCallback onCartTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _kCardBorder)),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heading + icons
          Row(
            children: [
              const Text(
                'Marketplace',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _kTextDark,
                ),
              ),
              const Spacer(),
              _IconBadge(
                icon: Icons.notifications_none_rounded,
                showDot: true,
                onTap: onNotificationTap,
              ),
              const SizedBox(width: 6),
              _IconBadge(
                icon: Icons.shopping_cart_outlined,
                count: cartCount,
                onTap: onCartTap,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Search bar
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: _kPageBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kCardBorder),
            ),
            child: TextField(
              controller: searchCtrl,
              onChanged: onQueryChanged,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 15, color: _kTextDark),
              decoration: InputDecoration(
                hintText: 'Search fruits, vegetables & more',
                hintStyle: const TextStyle(fontSize: 14, color: _kTextMuted),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: _kPrimaryGreen,
                  size: 22,
                ),
                suffixIcon: searchCtrl.text.isEmpty
                    ? const Icon(Icons.tune_rounded,
                        color: _kTextMuted, size: 20)
                    : IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: _kTextMuted,
                          size: 20,
                        ),
                        onPressed: () {
                          searchCtrl.clear();
                          onQueryChanged('');
                        },
                      ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Location information
          InkWell(
            onTap: onLocationTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: _kPrimaryGreen,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Deliver to',
                    style: TextStyle(fontSize: 13, color: _kTextMuted),
                  ),
                  const SizedBox(width: 4),
                  const Flexible(
                    child: Text(
                      'Kathmandu, Bagmati',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _kTextDark,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_drop_down_rounded,
                    color: _kTextMuted,
                    size: 20,
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.verified_rounded,
                    color: _kPrimaryGreen,
                    size: 15,
                  ),
                  const SizedBox(width: 3),
                  const Text(
                    'Verified sellers',
                    style: TextStyle(
                      fontSize: 12,
                      color: _kPrimaryGreen,
                      fontWeight: FontWeight.w600,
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

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.onTap,
    this.count = 0,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int count;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: _kPageBg,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: _kTextDark, size: 22),
            ),
          ),
        ),
        if (count > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Center(
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          )
        else if (showDot)
          const Positioned(right: 4, top: 4, child: _RedDot()),
      ],
    );
  }
}

class _RedDot extends StatelessWidget {
  const _RedDot();

  @override
  Widget build(BuildContext context) => Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.circle,
        ),
      );
}

/* ------------------------------------------------------------------ */
/* A. HORIZONTAL CATEGORY NAVIGATION                                   */
/* ------------------------------------------------------------------ */

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.selected, required this.onSelected});

  final ProduceCategory selected;
  final ValueChanged<ProduceCategory> onSelected;

  static const _icons = {
    ProduceCategory.all: Icons.grid_view_rounded,
    ProduceCategory.fruits: Icons.apple_rounded,
    ProduceCategory.vegetables: Icons.eco_rounded,
    ProduceCategory.leafyGreens: Icons.grass_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: ProduceCategory.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = ProduceCategory.values[index];
          final isSelected = category == selected;
          return Material(
            color: isSelected ? _kPrimaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => onSelected(category),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isSelected ? _kPrimaryGreen : _kCardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _icons[category],
                      size: 16,
                      color: isSelected ? Colors.white : _kPrimaryGreen,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      category.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : _kTextDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* B. TODAY'S FEATURED HARVEST (horizontal)                           */
/* ------------------------------------------------------------------ */

class _FeaturedHarvest extends StatelessWidget {
  const _FeaturedHarvest({required this.items, required this.onAddToCart});

  final List<ProduceItem> items;
  final ValueChanged<ProduceItem> onAddToCart;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 160,
            child: _FeaturedCard(item: item, onAddToCart: onAddToCart),
          );
        },
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.item, required this.onAddToCart});

  final ProduceItem item;
  final ValueChanged<ProduceItem> onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kCardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.5,
                child: _ProduceImage(path: item.imagePath),
              ),
              if (item.organic)
                const Positioned(left: 8, top: 8, child: _OrganicTag()),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _kTextDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.priceLabel} / ${item.unit}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: _kTextMuted),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: _AddButton(onTap: () => onAddToCart(item)),
                      ),
                    ],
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

/* ------------------------------------------------------------------ */
/* C. FARMER PROMOTIONAL SECTION                                       */
/* ------------------------------------------------------------------ */

class _FarmerPromoBanner extends StatelessWidget {
  const _FarmerPromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [_kPrimaryGreen, _kPrimaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(46),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.agriculture_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Want to sell your produce?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'List your harvest and reach thousands of buyers.',
                  style: TextStyle(
                    color: Colors.white.withAlpha(230),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {},
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            color: _kPrimaryGreen,
                            size: 16,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Sell Produce',
                            style: TextStyle(
                              color: _kPrimaryGreen,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* D. AVAILABLE PRODUCE (2-column grid)                               */
/* ------------------------------------------------------------------ */

class _AvailableGrid extends StatelessWidget {
  const _AvailableGrid({required this.items, required this.onAddToCart});

  final List<ProduceItem> items;
  final ValueChanged<ProduceItem> onAddToCart;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            'No produce found. Try another search.',
            style: TextStyle(color: _kTextMuted),
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      // Fixed card height so the content never overflows on narrower phones.
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 285,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _ProduceCard(item: item, onAddToCart: onAddToCart);
      },
    );
  }
}

class _ProduceCard extends StatelessWidget {
  const _ProduceCard({required this.item, required this.onAddToCart});

  final ProduceItem item;
  final ValueChanged<ProduceItem> onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kCardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product photograph
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.6,
                child: _ProduceImage(path: item.imagePath),
              ),
              if (item.organic)
                const Positioned(left: 8, top: 8, child: _OrganicTag()),
            ],
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product name
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _kTextDark,
                    ),
                  ),
                  const SizedBox(height: 2),

                  // Price
                  Row(
                    children: [
                      Text(
                        item.priceLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _kPrimaryGreen,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          ' / ${item.unit}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: _kTextMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),

                  // Location
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 12,
                        color: _kTextMuted,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          item.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: _kTextMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),

                  // Seller
                  Row(
                    children: [
                      const Icon(
                        Icons.person_rounded,
                        size: 12,
                        color: _kTextMuted,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          item.seller,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: _kTextMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Available quantity
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _kSoftGreen,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      item.availableQty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: _kPrimaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Details + Add-to-cart buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text('Details for ${item.name}: ${item.availableQty} from ${item.seller} (${item.location})'),
                                  backgroundColor: _kPrimaryDark,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _kPrimaryGreen,
                            side: const BorderSide(color: _kPrimaryGreen),
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            minimumSize: const Size(0, 32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            textStyle: const TextStyle(fontSize: 11.5),
                          ),
                          child: const Text('Details'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _AddButton(onTap: () => onAddToCart(item)),
                      ),
                    ],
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

/* ------------------------------------------------------------------ */
/* Shared small widgets                                               */
/* ------------------------------------------------------------------ */

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: _kPrimaryGreen,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: _kTextDark,
            ),
          ),
          const Spacer(),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(fontSize: 12, color: _kTextMuted),
            ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _kPrimaryGreen,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_shopping_cart_rounded,
                color: Colors.white,
                size: 15,
              ),
              SizedBox(width: 4),
              Text(
                'Add',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
