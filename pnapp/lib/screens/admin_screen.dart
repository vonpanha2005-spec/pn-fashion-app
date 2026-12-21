import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/pn_models.dart';
import '../services/pn_store.dart';
import '../theme/pn_theme.dart';
import 'splash_slideshow_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final PnStore store;

  const AdminDashboardScreen({super.key, required this.store});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int? _selectedCategoryId; // null = All Categories
  String _productSearch = '';
  final TextEditingController _productSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _productSearchCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: PnColors.dark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final s = widget.store;
        final isDesktop = PnResponsive.isDesktop(context);

        return Scaffold(
          backgroundColor: PnColors.cardGray,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: PnColors.dark, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Row(
              children: [
                Icon(Icons.admin_panel_settings_rounded, color: PnColors.pinkVibrant, size: 24),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Admin Dashboard',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: PnColors.dark,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: PnColors.pinkSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_user_rounded, size: 14, color: PnColors.pinkVibrant),
                      SizedBox(width: 4),
                      Text(
                        'ADMIN',
                        style: TextStyle(
                          color: PnColors.pinkVibrant,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: PnColors.pinkVibrant,
              unselectedLabelColor: PnColors.muted,
              indicatorColor: PnColors.pinkVibrant,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              tabs: [
                Tab(text: 'Products (${s.products.length})'),
                Tab(text: 'Categories (${s.categories.length})'),
                Tab(text: 'Promotions (${s.promotions.length})'),
                Tab(text: 'Slides & Banners (${s.introSlides.length + s.homeBanners.length})'),
                Tab(text: 'Orders (${s.orders.length})'),
              ],
            ),
          ),
          body: PnWebFrame(
            maxWidth: 1180,
            child: Column(
              children: [
                // Summary Stats Strip
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _StatChip(
                          icon: Icons.checkroom_rounded,
                          label: 'Products',
                          value: '${s.products.length}',
                          color: PnColors.pinkVibrant,
                        ),
                        const SizedBox(width: 10),
                        _StatChip(
                          icon: Icons.category_rounded,
                          label: 'Categories',
                          value: '${s.categories.length}',
                          color: const Color(0xFF7C3AED),
                        ),
                        const SizedBox(width: 10),
                        _StatChip(
                          icon: Icons.local_offer_rounded,
                          label: 'Active Promos',
                          value: '${s.activePromotions.length}',
                          color: const Color(0xFFEA580C),
                        ),
                        const SizedBox(width: 10),
                        _StatChip(
                          icon: Icons.payments_rounded,
                          label: 'Revenue',
                          value: '\$${s.totalRevenue.toStringAsFixed(2)}',
                          color: PnColors.deliveredText,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildProductsTab(s, isDesktop),
                      _buildCategoriesTab(s, isDesktop),
                      _buildPromotionsTab(s, isDesktop),
                      _buildSlidesAndBannersTab(s),
                      _buildOrdersTab(s),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== 1. PRODUCTS TAB ====================
  Widget _buildProductsTab(PnStore s, bool isDesktop) {
    final validSelectedCatId =
        (_selectedCategoryId != null && s.categories.any((c) => c.id == _selectedCategoryId))
            ? _selectedCategoryId
            : null;
    final query = _productSearch.trim().toLowerCase();
    final filteredProducts = s.products.where((p) {
      final matchesCat = validSelectedCatId == null || p.categoryId == validSelectedCatId;
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.categoryName.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _SectionActionHeader(
          title: 'Manage Products',
          subtitle: 'Add new items or edit price, discount & image',
          buttonLabel: 'Add Product',
          onPressed: () => _openProductDialog(),
        ),
        const SizedBox(height: 12),
        // Search + Category Dropdown Filter Bar
        Row(
          children: [
            Expanded(
              flex: 5,
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: PnColors.borderGray),
                ),
                child: TextField(
                  controller: _productSearchCtrl,
                  onChanged: (v) => setState(() => _productSearch = v),
                  style: const TextStyle(fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    hintStyle: const TextStyle(fontSize: 13, color: PnColors.muted),
                    prefixIcon: const Icon(Icons.search_rounded, size: 19, color: PnColors.muted),
                    suffixIcon: _productSearch.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 17, color: PnColors.muted),
                            onPressed: () {
                              _productSearchCtrl.clear();
                              setState(() => _productSearch = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: validSelectedCatId != null ? PnColors.pinkVibrant : PnColors.borderGray,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int?>(
                    value: validSelectedCatId,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: PnColors.dark, size: 20),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: PnColors.dark,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(
                          'All (${s.products.length})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ...s.categories.map((c) {
                        final count = s.productCountForCategory(c.id);
                        return DropdownMenuItem<int?>(
                          value: c.id,
                          child: Text(
                            '${c.name} ($count)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }),
                    ],
                    onChanged: (val) => setState(() => _selectedCategoryId = val),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Quick Category Filter Pills
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    'All (${s.products.length})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: validSelectedCatId == null ? Colors.white : PnColors.dark,
                    ),
                  ),
                  selected: validSelectedCatId == null,
                  selectedColor: PnColors.pinkVibrant,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: validSelectedCatId == null ? PnColors.pinkVibrant : PnColors.borderGray,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (_) => setState(() => _selectedCategoryId = null),
                ),
              ),
              ...s.categories.map((c) {
                final selected = validSelectedCatId == c.id;
                final count = s.productCountForCategory(c.id);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      '${c.name} ($count)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : PnColors.dark,
                      ),
                    ),
                    selected: selected,
                    selectedColor: PnColors.pinkVibrant,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected ? PnColors.pinkVibrant : PnColors.borderGray,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onSelected: (_) => setState(() => _selectedCategoryId = selected ? null : c.id),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Showing ${filteredProducts.length} of ${s.products.length} products',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: PnColors.muted),
        ),
        const SizedBox(height: 8),
        if (filteredProducts.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PnColors.borderGray),
            ),
            child: const Column(
              children: [
                Icon(Icons.inventory_2_outlined, size: 38, color: PnColors.muted),
                SizedBox(height: 8),
                Text(
                  'No products found in this category',
                  style: TextStyle(fontWeight: FontWeight.w700, color: PnColors.dark),
                ),
              ],
            ),
          ),
        ...filteredProducts.map((p) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PnColors.borderGray),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 66,
                    height: 66,
                    color: PnColors.cardGray,
                    child: PnAssetImage(path: p.imageAsset, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                                color: PnColors.dark,
                              ),
                            ),
                          ),
                          if (p.isPopular)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: PnColors.pinkSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'HOT',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: PnColors.pinkVibrant,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${p.categoryName} • Sizes: ${p.sizes.join(", ")}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: PnColors.muted),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '\$${p.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14.5,
                              color: PnColors.pinkVibrant,
                            ),
                          ),
                          if (p.originalPrice > p.price) ...[
                            const SizedBox(width: 6),
                            Text(
                              '\$${p.originalPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: PnColors.muted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                          if (p.discountPercent > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: PnColors.pinkVibrant,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '-${p.discountPercent}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      tooltip: 'Edit product',
                      icon: const Icon(Icons.edit_rounded, color: PnColors.dark, size: 20),
                      onPressed: () => _openProductDialog(existing: p),
                    ),
                    IconButton(
                      tooltip: 'Delete product',
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                      onPressed: () => _confirmDelete(
                        title: 'Delete "${p.name}"?',
                        onConfirm: () {
                          s.deleteProduct(p.id);
                          _snack('Deleted product "${p.name}"');
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ==================== 2. CATEGORIES TAB ====================
  Widget _buildCategoriesTab(PnStore s, bool isDesktop) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _SectionActionHeader(
          title: 'Manage Categories',
          subtitle: 'Create new categories or edit icon & group',
          buttonLabel: 'Add Category',
          onPressed: () => _openCategoryDialog(),
        ),
        const SizedBox(height: 12),
        ...s.categories.map((c) {
          final count = s.productCountForCategory(c.id);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PnColors.borderGray),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 56,
                    height: 56,
                    color: PnColors.cardGray,
                    child: PnAssetImage(path: c.iconAsset, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: PnColors.dark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Group: ${c.group} • $count products',
                        style: const TextStyle(fontSize: 12.5, color: PnColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit category',
                  icon: const Icon(Icons.edit_rounded, color: PnColors.dark, size: 20),
                  onPressed: () => _openCategoryDialog(existing: c),
                ),
                IconButton(
                  tooltip: 'Delete category',
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                  onPressed: () => _confirmDelete(
                    title: 'Delete category "${c.name}"?',
                    onConfirm: () {
                      s.deleteCategory(c.id);
                      _snack('Deleted category "${c.name}"');
                    },
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ==================== 3. PROMOTIONS TAB ====================
  Widget _buildPromotionsTab(PnStore s, bool isDesktop) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _SectionActionHeader(
          title: 'Manage Promotions & Banners',
          subtitle: 'Active promotions appear on Home & work as checkout codes',
          buttonLabel: 'Add Promo',
          onPressed: () => _openPromotionDialog(),
        ),
        const SizedBox(height: 12),
        ...s.promotions.map((promo) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: promo.isActive ? PnColors.pinkVibrant.withValues(alpha: 0.45) : PnColors.borderGray,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 62,
                        height: 62,
                        color: PnColors.cardGray,
                        child: PnAssetImage(path: promo.imageAsset, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            promo.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: PnColors.dark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            promo.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: PnColors.muted),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: PnColors.pinkSoft,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'CODE: ${promo.code}',
                                  style: const TextStyle(
                                    color: PnColors.pinkVibrant,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: PnColors.dark,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '-${promo.discountPercent}% OFF',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Switch(
                      value: promo.isActive,
                      activeThumbColor: PnColors.pinkVibrant,
                      onChanged: (_) {
                        s.togglePromotionActive(promo.id);
                        _snack(promo.isActive ? 'Promotion paused' : 'Promotion activated');
                      },
                    ),
                    Text(
                      promo.isActive ? 'Active' : 'Paused',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: promo.isActive ? PnColors.deliveredText : PnColors.muted,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: PnColors.pinkVibrant),
                      onPressed: () {
                        s.sendPromotionNotification(promo);
                        _snack('Sent promo notification "${promo.code}" to customers!');
                      },
                      icon: const Icon(Icons.notifications_active_rounded, size: 17),
                      label: const Text('Notify', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    TextButton.icon(
                      onPressed: () => _openPromotionDialog(existing: promo),
                      icon: const Icon(Icons.edit_rounded, size: 17),
                      label: const Text('Edit'),
                    ),
                    IconButton(
                      tooltip: 'Delete promotion',
                      color: Colors.redAccent,
                      onPressed: () => _confirmDelete(
                        title: 'Delete promotion "${promo.code}"?',
                        onConfirm: () {
                          s.deletePromotion(promo.id);
                          _snack('Deleted promotion "${promo.code}"');
                        },
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ==================== 4. SLIDES & BANNERS TAB ====================
  Widget _buildSlidesAndBannersTab(PnStore s) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
      children: [
        // Section A: Intro Slideshow (Before Entering App)
        _SectionActionHeader(
          title: 'Intro Slideshow (Before App)',
          subtitle: 'Slides shown when opening PN-Fashion',
          buttonLabel: 'Add Slide',
          onPressed: () => _openSlideDialog(isHomeBanner: false),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SplashSlideshowScreen(
                    slides: s.introSlides,
                    onFinished: () => Navigator.pop(context),
                  ),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: PnColors.pinkVibrant,
              side: const BorderSide(color: PnColors.pinkVibrant),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
            label: const Text('Preview Intro Slideshow', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 10),
        ...s.introSlides.map((slide) => _buildSlideCard(
              slide: slide,
              canDelete: s.introSlides.length > 1,
              onEdit: () => _openSlideDialog(isHomeBanner: false, existing: slide),
              onDelete: () => _confirmDelete(
                title: 'Delete intro slide "${slide.title.replaceAll('\n', ' ')}"?',
                onConfirm: () {
                  s.deleteIntroSlide(slide.id);
                  _snack('Intro slide deleted');
                },
              ),
            )),
        const SizedBox(height: 24),
        // Section B: Home Top Hero Banners (Inside App)
        _SectionActionHeader(
          title: 'Home Top Banners (Inside App)',
          subtitle: 'Hero carousel shown at the top of Home screen',
          buttonLabel: 'Add Banner',
          onPressed: () => _openSlideDialog(isHomeBanner: true),
        ),
        const SizedBox(height: 10),
        ...s.homeBanners.map((banner) => _buildSlideCard(
              slide: banner,
              canDelete: s.homeBanners.length > 1,
              onEdit: () => _openSlideDialog(isHomeBanner: true, existing: banner),
              onDelete: () => _confirmDelete(
                title: 'Delete home banner "${banner.title.replaceAll('\n', ' ')}"?',
                onConfirm: () {
                  s.deleteHomeBanner(banner.id);
                  _snack('Home banner deleted');
                },
              ),
            )),
      ],
    );
  }

  Widget _buildSlideCard({
    required SlideBannerModel slide,
    required bool canDelete,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PnColors.borderGray),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 68,
              height: 68,
              color: PnColors.cardGray,
              child: PnAssetImage(path: slide.imageAsset, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slide.tag,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: PnColors.pinkVibrant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  slide.title.replaceAll('\n', ' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: PnColors.dark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  slide.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: PnColors.muted),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_rounded, color: PnColors.dark, size: 20),
                onPressed: onEdit,
              ),
              if (canDelete)
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                  onPressed: onDelete,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openSlideDialog({
    required bool isHomeBanner,
    SlideBannerModel? existing,
  }) async {
    final tagCtrl = TextEditingController(
      text: existing?.tag ?? (isHomeBanner ? 'FEATURED' : 'NEW COLLECTION'),
    );
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final subCtrl = TextEditingController(text: existing?.subtitle ?? '');
    final imgCtrl = TextEditingController(
      text: existing?.imageAsset ??
          (isHomeBanner ? 'assets/images/hero_banner.png' : 'assets/images/prod_la.png'),
    );
    bool isFullImage = existing?.isFullImage ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                existing == null
                    ? (isHomeBanner ? 'Add Home Banner' : 'Add Intro Slide')
                    : (isHomeBanner ? 'Edit Home Banner' : 'Edit Intro Slide'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: tagCtrl,
                        decoration: const InputDecoration(labelText: 'Badge Tag (e.g. NEW COLLECTION)'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(labelText: 'Title'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: subCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Subtitle'),
                      ),
                      if (isHomeBanner) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Full Photo Banner', style: TextStyle(fontSize: 13.5)),
                          value: isFullImage,
                          activeThumbColor: PnColors.pinkVibrant,
                          onChanged: (v) => setDialogState(() => isFullImage = v),
                        ),
                      ],
                      const SizedBox(height: 10),
                      _ImagePickerField(
                        controller: imgCtrl,
                        onChanged: () => setDialogState(() {}),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PnColors.pinkVibrant,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    if (isHomeBanner) {
                      if (existing == null) {
                        widget.store.addHomeBanner(
                          tag: tagCtrl.text,
                          title: titleCtrl.text,
                          subtitle: subCtrl.text,
                          imageAsset: imgCtrl.text,
                          isFullImage: isFullImage,
                        );
                        _snack('Added Home Banner');
                      } else {
                        widget.store.updateHomeBanner(
                          id: existing.id,
                          tag: tagCtrl.text,
                          title: titleCtrl.text,
                          subtitle: subCtrl.text,
                          imageAsset: imgCtrl.text,
                          isFullImage: isFullImage,
                        );
                        _snack('Updated Home Banner');
                      }
                    } else {
                      if (existing == null) {
                        widget.store.addIntroSlide(
                          tag: tagCtrl.text,
                          title: titleCtrl.text,
                          subtitle: subCtrl.text,
                          imageAsset: imgCtrl.text,
                        );
                        _snack('Added Intro Slide');
                      } else {
                        widget.store.updateIntroSlide(
                          id: existing.id,
                          tag: tagCtrl.text,
                          title: titleCtrl.text,
                          subtitle: subCtrl.text,
                          imageAsset: imgCtrl.text,
                        );
                        _snack('Updated Intro Slide');
                      }
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(existing == null ? 'Add' : 'Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==================== 5. ORDERS TAB ====================
  Widget _buildOrdersTab(PnStore s) {
    const statuses = ['Pending', 'Processing', 'Shipping', 'Delivered', 'Cancelled'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        const Text(
          'Customer Orders',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PnColors.dark),
        ),
        const SizedBox(height: 4),
        const Text(
          'Update order status in real time',
          style: TextStyle(fontSize: 12.5, color: PnColors.muted),
        ),
        const SizedBox(height: 12),
        ...s.orders.map((order) {
          final currentStatus = statuses.contains(order.status) ? order.status : 'Processing';
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PnColors.borderGray),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      order.orderCode,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: PnColors.dark,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '\$${order.totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: PnColors.pinkVibrant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${order.dateText} • ${order.totalItemsCount} items • ${order.paymentMethod}',
                  style: const TextStyle(fontSize: 12, color: PnColors.muted),
                ),
                const SizedBox(height: 4),
                Text(
                  order.shippingAddress,
                  style: const TextStyle(fontSize: 12, color: PnColors.dark),
                ),
                if (order.items.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: PnColors.cardGray,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: order.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: 46,
                                  height: 46,
                                  color: Colors.white,
                                  child: PnAssetImage(
                                    path: item.product.imageAsset,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: PnColors.dark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Size: ${item.selectedSize} • ${item.selectedColor} • x${item.quantity}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: PnColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '\$${(item.unitPrice * item.quantity).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: PnColors.dark,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Status:',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: currentStatus,
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(12),
                      items: statuses
                          .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          s.updateOrderStatus(order.id, val);
                          _snack('Order ${order.orderCode} updated to $val');
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ==================== DIALOGS ====================

  Future<void> _openCategoryDialog({CategoryModel? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final imgCtrl = TextEditingController(
      text: existing?.iconAsset ?? 'assets/images/cat_tshirt.png',
    );
    String group = existing?.group ?? 'Men';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                existing == null ? 'Add New Category' : 'Edit Category',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'Category Name (e.g. Sneakers)'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: group,
                        decoration: const InputDecoration(labelText: 'Group'),
                        items: const ['Men', 'Women', 'Accessories']
                            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                            .toList(),
                        onChanged: (v) => setDialogState(() => group = v ?? 'Men'),
                      ),
                      const SizedBox(height: 12),
                      _ImagePickerField(
                        controller: imgCtrl,
                        onChanged: () => setDialogState(() {}),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PnColors.pinkVibrant,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    if (existing == null) {
                      widget.store.addCategory(
                        name: nameCtrl.text,
                        iconAsset: imgCtrl.text,
                        group: group,
                      );
                      _snack('Added category "${nameCtrl.text.trim()}"');
                    } else {
                      widget.store.updateCategory(
                        id: existing.id,
                        name: nameCtrl.text,
                        iconAsset: imgCtrl.text,
                        group: group,
                      );
                      _snack('Updated category "${nameCtrl.text.trim()}"');
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(existing == null ? 'Create' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openProductDialog({ProductModel? existing}) async {
    final cats = widget.store.categories;
    int selectedCatId = existing?.categoryId ?? (cats.isNotEmpty ? cats.first.id : 1);
    if (!cats.any((c) => c.id == selectedCatId) && cats.isNotEmpty) {
      selectedCatId = cats.first.id;
    }

    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.price.toStringAsFixed(2) : '',
    );
    final origPriceCtrl = TextEditingController(
      text: existing != null ? existing.originalPrice.toStringAsFixed(2) : '',
    );
    final discountCtrl = TextEditingController(
      text: existing != null ? '${existing.discountPercent}' : '0',
    );
    final sizesCtrl = TextEditingController(
      text: existing != null ? existing.sizes.join(',') : 'S,M,L,XL',
    );
    final imgCtrl = TextEditingController(
      text: existing?.imageAsset ?? 'assets/images/prod_la.png',
    );
    bool isPopular = existing?.isPopular ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                existing == null ? 'Add New Product' : 'Edit Product',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'Product Name'),
                      ),
                      const SizedBox(height: 10),
                      if (cats.isNotEmpty)
                        DropdownButtonFormField<int>(
                          initialValue: selectedCatId,
                          decoration: const InputDecoration(labelText: 'Category'),
                          items: cats
                              .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                              .toList(),
                          onChanged: (v) => setDialogState(() => selectedCatId = v ?? selectedCatId),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: priceCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(labelText: 'Sale Price (\$)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: origPriceCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(labelText: 'Original (\$)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 80,
                            child: TextField(
                              controller: discountCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Off %'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: sizesCtrl,
                        decoration: const InputDecoration(labelText: 'Sizes (e.g. S,M,L,XL)'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Description'),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Show in Hot Deals', style: TextStyle(fontSize: 13.5)),
                        value: isPopular,
                        activeThumbColor: PnColors.pinkVibrant,
                        onChanged: (v) => setDialogState(() => isPopular = v),
                      ),
                      const SizedBox(height: 6),
                      _ImagePickerField(
                        controller: imgCtrl,
                        onChanged: () => setDialogState(() {}),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PnColors.pinkVibrant,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final price = double.tryParse(priceCtrl.text.trim());
                    if (nameCtrl.text.trim().isEmpty || price == null || price <= 0) return;
                    final orig = double.tryParse(origPriceCtrl.text.trim()) ?? price;
                    final disc = int.tryParse(discountCtrl.text.trim()) ?? 0;
                    final parsedSizes = sizesCtrl.text
                        .split(',')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList();

                    if (existing == null) {
                      widget.store.addProduct(
                        categoryId: selectedCatId,
                        name: nameCtrl.text,
                        description: descCtrl.text,
                        price: price,
                        originalPrice: orig,
                        discountPercent: disc,
                        imageAsset: imgCtrl.text,
                        sizes: parsedSizes,
                        isPopular: isPopular,
                      );
                      _snack('Added product "${nameCtrl.text.trim()}"');
                    } else {
                      widget.store.updateProduct(
                        id: existing.id,
                        categoryId: selectedCatId,
                        name: nameCtrl.text,
                        description: descCtrl.text,
                        price: price,
                        originalPrice: orig,
                        discountPercent: disc,
                        imageAsset: imgCtrl.text,
                        sizes: parsedSizes,
                        isPopular: isPopular,
                      );
                      _snack('Updated product "${nameCtrl.text.trim()}"');
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(existing == null ? 'Add Product' : 'Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openPromotionDialog({PromotionModel? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final subCtrl = TextEditingController(text: existing?.subtitle ?? '');
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final discCtrl = TextEditingController(
      text: existing != null ? '${existing.discountPercent}' : '20',
    );
    final imgCtrl = TextEditingController(
      text: existing?.imageAsset ?? 'assets/images/hero_banner.png',
    );
    bool isActive = existing?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                existing == null ? 'Create Promotion' : 'Edit Promotion',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(labelText: 'Promo Title (e.g. Summer Sale 25%)'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: subCtrl,
                        decoration: const InputDecoration(labelText: 'Subtitle / Description'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: codeCtrl,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(labelText: 'Promo Code (e.g. SUMMER25)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 100,
                            child: TextField(
                              controller: discCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Discount %'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Active Promotion', style: TextStyle(fontSize: 13.5)),
                        value: isActive,
                        activeThumbColor: PnColors.pinkVibrant,
                        onChanged: (v) => setDialogState(() => isActive = v),
                      ),
                      const SizedBox(height: 6),
                      _ImagePickerField(
                        controller: imgCtrl,
                        onChanged: () => setDialogState(() {}),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PnColors.pinkVibrant,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty || codeCtrl.text.trim().isEmpty) return;
                    final disc = int.tryParse(discCtrl.text.trim()) ?? 10;
                    if (existing == null) {
                      widget.store.addPromotion(
                        title: titleCtrl.text,
                        subtitle: subCtrl.text,
                        code: codeCtrl.text,
                        discountPercent: disc,
                        imageAsset: imgCtrl.text,
                        isActive: isActive,
                      );
                      _snack('Created promotion "${codeCtrl.text.trim().toUpperCase()}"');
                    } else {
                      widget.store.updatePromotion(
                        id: existing.id,
                        title: titleCtrl.text,
                        subtitle: subCtrl.text,
                        code: codeCtrl.text,
                        discountPercent: disc,
                        imageAsset: imgCtrl.text,
                        isActive: isActive,
                      );
                      _snack('Updated promotion "${codeCtrl.text.trim().toUpperCase()}"');
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(existing == null ? 'Create Promo' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete({
    required String title,
    required VoidCallback onConfirm,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              onConfirm();
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PnColors.borderGray),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: PnColors.dark,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 11.5, color: PnColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionActionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _SectionActionHeader({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: PnColors.dark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: PnColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: PnColors.pinkVibrant,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: onPressed,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(
            buttonLabel,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _ImagePickerField extends StatelessWidget {
  static const MethodChannel _galleryChannel = MethodChannel('com.pnfashion.pnapp/gallery');

  final TextEditingController controller;
  final VoidCallback onChanged;

  const _ImagePickerField({required this.controller, required this.onChanged});

  Future<void> _pickFromPhone(BuildContext context) async {
    try {
      final pickedPath = await _galleryChannel.invokeMethod<String>('pickImage');
      if (pickedPath != null && pickedPath.isNotEmpty) {
        controller.text = pickedPath;
        onChanged();
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open phone gallery on this device.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Product / Banner Image',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: PnColors.muted),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _pickFromPhone(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: PnColors.pinkVibrant,
              backgroundColor: PnColors.pinkSoft.withValues(alpha: 0.45),
              side: const BorderSide(color: PnColors.pinkVibrant, width: 1.3),
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.photo_library_rounded, size: 19),
            label: const Text(
              'Choose Photo from Phone Gallery',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 52,
                height: 52,
                color: PnColors.cardGray,
                child: PnAssetImage(path: controller.text.trim(), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: (_) => onChanged(),
                decoration: const InputDecoration(
                  hintText: 'Phone photo path, assets/..., or https://...',
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 54,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: PnStore.availableImageGallery.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final img = PnStore.availableImageGallery[idx];
              final selected = controller.text.trim() == img;
              return GestureDetector(
                onTap: () {
                  controller.text = img;
                  onChanged();
                },
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: PnColors.cardGray,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? PnColors.pinkVibrant : PnColors.borderGray,
                      width: selected ? 2.2 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: PnAssetImage(path: img, fit: BoxFit.cover),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
