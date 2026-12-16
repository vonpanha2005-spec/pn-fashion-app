import 'package:flutter/material.dart';
import '../models/pn_models.dart';
import '../services/pn_store.dart';
import '../theme/pn_theme.dart';
import 'account_screens.dart';

/// Screen 3 (`223427.png`): Category Product Listing Screen (Responsive 2 / 3 / 4 columns)
class CategoryProductsScreen extends StatefulWidget {
  final PnStore store;
  final CategoryModel category;
  final ValueChanged<int>? onJumpToTab;

  const CategoryProductsScreen({
    super.key,
    required this.store,
    required this.category,
    this.onJumpToTab,
  });

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  String _selectedGender = 'All';
  static const _filters = ['All', 'Men', 'Women', 'Unisex'];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final items = widget.store.products.where((p) {
          if (p.categoryId != widget.category.id) return false;
          if (_selectedGender == 'All') return true;
          return p.gender.toLowerCase() == _selectedGender.toLowerCase() ||
              p.gender == 'Unisex';
        }).toList();

        return Scaffold(
          backgroundColor: PnColors.bg,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.chevron_left_rounded, size: 28),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(widget.category.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded, size: 24),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SearchResultsScreen(
                        store: widget.store,
                        initialQuery: widget.category.shortHomeName,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: PnWebFrame(
            maxWidth: 1180,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = PnResponsive.productColumns(constraints.maxWidth);
                final aspect = PnResponsive.productAspectRatio(constraints.maxWidth);
                return Column(
                  children: [
                    Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filters.map((f) {
                            final active = _selectedGender == f;
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedGender = f),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: active ? PnColors.pinkVibrant : Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: active ? PnColors.pinkVibrant : PnColors.borderGray,
                                    ),
                                  ),
                                  child: Text(
                                    f,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: active ? Colors.white : PnColors.dark,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: items.isEmpty
                          ? const Center(
                              child: Text(
                                'No styles found in this filter.',
                                style: TextStyle(color: PnColors.muted),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: aspect,
                              ),
                              itemCount: items.length,
                              itemBuilder: (context, idx) {
                                final p = items[idx];
                                return PnProductCard(
                                  product: p,
                                  showDiscountBadge: false,
                                  isWishlisted: widget.store.isWishlisted(p.id),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailScreen(
                                          store: widget.store,
                                          product: p,
                                        ),
                                      ),
                                    );
                                  },
                                  onToggleWishlist: () => widget.store.toggleWishlist(p.id),
                                  onQuickAddCart: () {
                                    widget.store.addToCart(p);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Added "${p.name}" to cart'),
                                        duration: const Duration(milliseconds: 1100),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Screen 11 (`223619.png`): Search Results Screen (Responsive 2 / 3 / 4 columns)
class SearchResultsScreen extends StatefulWidget {
  final PnStore store;
  final String initialQuery;

  const SearchResultsScreen({
    super.key,
    required this.store,
    this.initialQuery = 'T-shirt',
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final TextEditingController _controller;
  String _sortBy = 'Relevance';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<ProductModel> _filteredProducts() {
    final q = _controller.text.trim().toLowerCase();
    var list = widget.store.products.where((p) {
      if (q.isEmpty) return true;
      final normalizedName = p.name.toLowerCase().replaceAll('-', '');
      final normalizedCat = p.categoryName.toLowerCase().replaceAll('-', '');
      final normalizedQ = q.replaceAll('-', '');
      return p.name.toLowerCase().contains(q) ||
          p.categoryName.toLowerCase().contains(q) ||
          normalizedName.contains(normalizedQ) ||
          normalizedCat.contains(normalizedQ);
    }).toList();

    if (_sortBy == 'Price: Low to High') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortBy == 'Price: High to Low') {
      list.sort((a, b) => b.price.compareTo(a.price));
    } else if (_sortBy == 'Top Rated') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  void _openSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final options = ['Relevance', 'Price: Low to High', 'Price: High to Low', 'Top Rated'];
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort By',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PnColors.dark),
              ),
              const SizedBox(height: 12),
              ...options.map(
                (opt) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    opt,
                    style: TextStyle(
                      fontWeight: _sortBy == opt ? FontWeight.w800 : FontWeight.w500,
                      color: _sortBy == opt ? PnColors.pinkVibrant : PnColors.dark,
                    ),
                  ),
                  trailing: _sortBy == opt
                      ? const Icon(Icons.check_circle_rounded, color: PnColors.pinkVibrant)
                      : null,
                  onTap: () {
                    setState(() => _sortBy = opt);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final results = _filteredProducts();
        final queryLabel = _controller.text.trim().isEmpty ? 'All' : _controller.text.trim();

        return Scaffold(
          backgroundColor: PnColors.bg,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.chevron_left_rounded, size: 28),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Search Results'),
          ),
          body: PnWebFrame(
            maxWidth: 1180,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = PnResponsive.productColumns(constraints.maxWidth);
                final aspect = PnResponsive.productAspectRatio(constraints.maxWidth);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: PnColors.borderGray),
                              ),
                              child: TextField(
                                controller: _controller,
                                onChanged: (_) => setState(() {}),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                decoration: InputDecoration(
                                  hintText: 'Search clothes...',
                                  prefixIcon: const Icon(Icons.search_rounded, color: PnColors.muted, size: 20),
                                  suffixIcon: _controller.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.close_rounded, size: 18),
                                          onPressed: () {
                                            _controller.clear();
                                            setState(() {});
                                          },
                                        )
                                      : null,
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: _openSortSheet,
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: PnColors.borderGray),
                              ),
                              child: const Icon(Icons.tune_rounded, color: PnColors.dark, size: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${results.length} results for “$queryLabel”',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: PnColors.dark,
                            ),
                          ),
                          GestureDetector(
                            onTap: _openSortSheet,
                            child: Row(
                              children: [
                                Text(
                                  _sortBy,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: PnColors.dark,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: results.isEmpty
                          ? const Center(
                              child: Text(
                                'No matching clothes found.',
                                style: TextStyle(color: PnColors.muted, fontSize: 14),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: aspect,
                              ),
                              itemCount: results.length,
                              itemBuilder: (context, idx) {
                                final p = results[idx];
                                return PnProductCard(
                                  product: p,
                                  showDiscountBadge: false,
                                  isWishlisted: widget.store.isWishlisted(p.id),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailScreen(
                                          store: widget.store,
                                          product: p,
                                        ),
                                      ),
                                    );
                                  },
                                  onToggleWishlist: () => widget.store.toggleWishlist(p.id),
                                  onQuickAddCart: () {
                                    widget.store.addToCart(p);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Added "${p.name}" to cart'),
                                        duration: const Duration(milliseconds: 1100),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Screen 4 (`223440.png`): Product Detail Screen (2-Column Desktop Website + Figma Vertical Mobile)
class ProductDetailScreen extends StatefulWidget {
  final PnStore store;
  final ProductModel product;

  const ProductDetailScreen({
    super.key,
    required this.store,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _photoIndex = 0;
  late String _selectedColor;
  late String _selectedSize;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.product.colors.first.name;
    _selectedSize = widget.product.sizes.contains('M') ? 'M' : widget.product.sizes.first;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final isWide = MediaQuery.sizeOf(context).width >= 860;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final liked = widget.store.isWishlisted(p.id);

        if (isWide) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(p.name),
            ),
            body: PnWebFrame(
              maxWidth: 1120,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _buildGalleryBox(p, liked, height: 470, showBackBtn: false),
                    ),
                    const SizedBox(width: 36),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProductInfoBody(p),
                          const SizedBox(height: 24),
                          _buildActionButtons(p, liked),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: PnWebFrame(
              maxWidth: 640,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                            child: _buildGalleryBox(p, liked, height: 335, showBackBtn: true),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                            child: _buildProductInfoBody(p),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                    child: _buildActionButtons(p, liked),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGalleryBox(ProductModel p, bool liked, {required double height, required bool showBackBtn}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: PnColors.cardGray,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          PageView.builder(
            itemCount: 4,
            onPageChanged: (i) => setState(() => _photoIndex = i),
            itemBuilder: (_, _) => Padding(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 36),
              child: PnAssetImage(
                path: p.imageAsset,
                fit: BoxFit.contain,
              ),
            ),
          ),
          if (showBackBtn)
            Positioned(
              top: 14,
              left: 14,
              child: _circleBtn(
                icon: Icons.chevron_left_rounded,
                onTap: () => Navigator.pop(context),
              ),
            ),
          Positioned(
            top: 14,
            right: 14,
            child: _circleBtn(
              icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              iconColor: liked ? PnColors.pinkVibrant : PnColors.dark,
              onTap: () => widget.store.toggleWishlist(p.id),
            ),
          ),
          Positioned(
            bottom: 38,
            right: 16,
            child: _circleBtn(
              icon: Icons.ios_share_rounded,
              iconSize: 20,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Link copied for ${p.name}'),
                    duration: const Duration(milliseconds: 1100),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: 14,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (idx) {
                final active = idx == _photoIndex;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? PnColors.pinkVibrant
                        : PnColors.lightMuted.withValues(alpha: 0.45),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfoBody(ProductModel p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.name,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: PnColors.dark,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: PnColors.starAmber, size: 18),
            const SizedBox(width: 4),
            Text(
              p.rating.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: PnColors.dark,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '(${p.reviewCount} reviews)',
              style: const TextStyle(fontSize: 13.5, color: PnColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              '\$${p.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: PnColors.pinkVibrant,
              ),
            ),
            const SizedBox(width: 12),
            if (p.originalPrice > p.price)
              Text(
                '\$${p.originalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  color: PnColors.lightMuted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            const Spacer(),
            if (p.discountPercent > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: PnColors.pinkVibrant,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '-${p.discountPercent}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'Color',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: PnColors.dark,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: p.colors.map((c) {
            final selected = _selectedColor == c.name;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = c.name),
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? PnColors.pinkBadgeBg : Colors.transparent,
                  border: Border.all(
                    color: selected ? PnColors.pinkVibrant : Colors.transparent,
                    width: 1.6,
                  ),
                ),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: c.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: PnColors.borderGray,
                      width: 1,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        const Text(
          'Size',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: PnColors.dark,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: p.sizes.map((s) {
            final selected = _selectedSize == s;
            return GestureDetector(
              onTap: () => setState(() => _selectedSize = s),
              child: Container(
                constraints: const BoxConstraints(minWidth: 56),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? PnColors.pinkVibrant : PnColors.cardGray,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? PnColors.pinkVibrant : PnColors.borderGray,
                  ),
                ),
                child: Text(
                  s,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : PnColors.dark,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Quantity',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: PnColors.dark,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: PnColors.cardGray,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 18),
                  ),
                  Container(
                    width: 44,
                    height: 36,
                    alignment: Alignment.center,
                    color: Colors.white,
                    child: Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: PnColors.dark,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add_rounded, size: 18, color: PnColors.dark),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          p.description,
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.5,
            color: PnColors.muted,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(ProductModel p, bool liked) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: () {
              widget.store.addToCart(
                p,
                size: _selectedSize,
                color: _selectedColor,
                quantity: _quantity,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Added $_quantity × ${p.name} ($_selectedSize) to Cart'),
                  duration: const Duration(milliseconds: 1300),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: PnColors.pinkVibrant,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            icon: const Icon(Icons.shopping_cart_outlined, size: 20),
            label: const Text(
              'Add to Cart',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => widget.store.toggleWishlist(p.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: PnColors.dark,
              side: const BorderSide(color: PnColors.pinkVibrant, width: 1.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            icon: Icon(
              liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: liked ? PnColors.pinkVibrant : PnColors.dark,
              size: 20,
            ),
            label: Text(
              liked ? 'Saved in Wishlist' : 'Add to Wishlist',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleBtn({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = PnColors.dark,
    double iconSize = 23,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: iconSize),
      ),
    );
  }
}

/// Screen 6 (`223510.png`): Checkout Screen (2-Column Desktop Website + Figma Vertical Mobile)
class CheckoutScreen extends StatelessWidget {
  final PnStore store;

  const CheckoutScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 880;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final addr = store.defaultAddress;
        final sub = store.cartSubtotal;
        final ship = store.shippingFee;
        final total = store.cartTotal;
        final methods = ['ABA Pay', 'Wing Pay', 'Cash on Delivery'];

        return Scaffold(
          backgroundColor: PnColors.bg,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.chevron_left_rounded, size: 28),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Checkout'),
          ),
          body: isWide
              ? PnWebFrame(
                  maxWidth: 1100,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(26),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _buildAddressAndPaymentColumn(context, addr, methods),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          flex: 4,
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: PnColors.borderGray),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildOrderSummaryBlock(sub, ship, total),
                                const SizedBox(height: 22),
                                _buildPlaceOrderButton(context),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : PnWebFrame(
                  maxWidth: 640,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildAddressAndPaymentColumn(context, addr, methods),
                              const SizedBox(height: 28),
                              _buildOrderSummaryBlock(sub, ship, total),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
                        child: _buildPlaceOrderButton(context),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildAddressAndPaymentColumn(BuildContext context, AddressModel addr, List<String> methods) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on_outlined, size: 22, color: PnColors.dark),
            const SizedBox(width: 6),
            const Text(
              'Shipping Address',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PnColors.dark),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MyAddressScreen(store: store)),
                );
              },
              child: const Row(
                children: [
                  Text('Manage', style: TextStyle(fontSize: 13, color: PnColors.dark)),
                  Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MyAddressScreen(store: store)),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PnColors.borderGray.withValues(alpha: 0.7)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: PnColors.cardGray,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.location_on_outlined, color: PnColors.dark),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        addr.fullName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: PnColors.dark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        addr.phone,
                        style: const TextStyle(fontSize: 13.5, color: PnColors.muted),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        addr.address,
                        style: const TextStyle(fontSize: 13, color: PnColors.muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: PnColors.dark),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Icon(Icons.credit_card_rounded, size: 21, color: PnColors.dark),
            const SizedBox(width: 8),
            const Text(
              'Payment Method',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PnColors.dark),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PaymentMethodsScreen(store: store)),
                );
              },
              child: const Row(
                children: [
                  Text('Select Payment', style: TextStyle(fontSize: 13, color: PnColors.dark)),
                  Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PnColors.borderGray.withValues(alpha: 0.7)),
          ),
          child: Column(
            children: List.generate(methods.length, (i) {
              final m = methods[i];
              final selected = store.selectedPaymentMethod == m;
              return Column(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => store.selectPayment(m),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? PnColors.pinkVibrant : PnColors.lightMuted,
                                width: selected ? 2 : 1.4,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: selected
                                ? Container(
                                    width: 11,
                                    height: 11,
                                    decoration: const BoxDecoration(
                                      color: PnColors.pinkVibrant,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 14),
                          PnPaymentBadge(method: m),
                          const SizedBox(width: 14),
                          Text(
                            m,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: PnColors.dark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < methods.length - 1)
                    Divider(height: 1, indent: 16, endIndent: 16, color: PnColors.borderGray.withValues(alpha: 0.7)),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummaryBlock(double sub, double ship, double total) {
    final promoDiscount = store.promoDiscountAmount;
    final activePromos = store.activePromotions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (activePromos.isNotEmpty) ...[
          const Text(
            'Promo Code',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: PnColors.dark),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: activePromos.map((p) {
              final selected = store.appliedPromo?.id == p.id;
              return ChoiceChip(
                label: Text(
                  '${p.code} (-${p.discountPercent}%)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: selected ? Colors.white : PnColors.pinkVibrant,
                  ),
                ),
                selected: selected,
                selectedColor: PnColors.pinkVibrant,
                backgroundColor: PnColors.pinkSoft,
                side: BorderSide(color: PnColors.pinkVibrant.withValues(alpha: 0.4)),
                onSelected: (_) {
                  if (selected) {
                    store.clearPromoCode();
                  } else {
                    store.applyPromoCode(p.code);
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ],
        const Text(
          'Order Summary',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PnColors.dark),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Subtotal', style: TextStyle(fontSize: 15, color: PnColors.dark)),
            Text(
              '\$${sub.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: PnColors.dark),
            ),
          ],
        ),
        if (promoDiscount > 0) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Promo (${store.appliedPromo!.code} -${store.appliedPromo!.discountPercent}%)',
                style: const TextStyle(fontSize: 14.5, color: PnColors.pinkVibrant, fontWeight: FontWeight.w700),
              ),
              Text(
                '-\$${promoDiscount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: PnColors.pinkVibrant,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shipping', style: TextStyle(fontSize: 15, color: PnColors.dark)),
            Text(
              ship == 0 ? 'Free (\$0.00)' : '\$${ship.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: ship == 0 ? PnColors.deliveredText : PnColors.dark,
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Divider(height: 1, color: PnColors.borderGray),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: PnColors.dark),
            ),
            Text(
              '\$${total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: PnColors.pinkVibrant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlaceOrderButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: () {
          final created = store.placeOrder();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => OrderConfirmationScreen(
                store: store,
                order: created,
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: PnColors.pinkVibrant,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
        icon: const Icon(Icons.lock_rounded, size: 19),
        label: const Text(
          'Place Order',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

/// Screen 7 (`223638.png`): Order Confirmation Screen
class OrderConfirmationScreen extends StatelessWidget {
  final PnStore store;
  final OrderEntry order;

  const OrderConfirmationScreen({
    super.key,
    required this.store,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PnColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Order Confirmation'),
      ),
      body: PnWebFrame(
        maxWidth: 540,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const SizedBox(height: 22),
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: PnColors.deliveredBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.check_rounded, size: 38, color: PnColors.dark),
              ),
              const SizedBox(height: 22),
              const Text(
                'Order placed!',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: PnColors.dark),
              ),
              const SizedBox(height: 10),
              const Text(
                'Thanks for shopping with PN Fashion. You can view your order under My Orders.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, height: 1.45, color: PnColors.muted),
              ),
              const SizedBox(height: 26),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: PnColors.borderGray),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order summary',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: PnColors.dark),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal', style: TextStyle(fontSize: 14, color: PnColors.muted)),
                        Text(
                          '\$${order.subtotal.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: PnColors.dark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Shipping', style: TextStyle(fontSize: 14, color: PnColors.muted)),
                        Text(
                          '\$${order.shippingFee.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: PnColors.dark),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: PnColors.borderGray),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: PnColors.dark),
                        ),
                        Text(
                          '\$${order.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: PnColors.dark),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => MyOrdersScreen(store: store)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PnColors.pinkVibrant,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('View My Orders', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PnColors.dark,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: PnColors.borderGray),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Continue Shopping', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
