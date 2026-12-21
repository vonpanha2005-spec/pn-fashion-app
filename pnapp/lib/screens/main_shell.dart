import 'dart:async';
import 'package:flutter/material.dart';
import '../models/pn_models.dart';
import '../services/pn_store.dart';
import '../theme/pn_theme.dart';
import 'account_screens.dart';
import 'admin_screen.dart';
import 'shop_screens.dart';

class MainShell extends StatefulWidget {
  final PnStore store;
  const MainShell({super.key, required this.store});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  void _switchTab(int idx) => setState(() => _tabIndex = idx);

  @override
  Widget build(BuildContext context) {
    final isDesktop = PnResponsive.isDesktop(context);
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return Scaffold(
          appBar: isDesktop ? _buildDesktopWebNavbar(context) : null,
          body: IndexedStack(
            index: _tabIndex,
            children: [
              _HomeTab(store: widget.store, onSwitchTab: _switchTab),
              _CategoriesTab(store: widget.store, onBackHome: () => _switchTab(0)),
              _WishlistTab(store: widget.store),
              _CartTab(store: widget.store, onBackHome: () => _switchTab(0)),
              _ProfileTab(store: widget.store, onSwitchTab: _switchTab),
            ],
          ),
          bottomNavigationBar: isDesktop ? null : _buildBottomNav(),
        );
      },
    );
  }

  /// Sticky Modern E-Commerce Website Top Navigation Bar on wide screens (>= 900px)
  PreferredSizeWidget _buildDesktopWebNavbar(BuildContext context) {
    final cartCount = widget.store.totalCartBadgeCount;
    final unreadCount = widget.store.unreadNotificationCount;
    final navItems = [
      (0, 'Home', Icons.home_outlined),
      (1, 'Categories', Icons.grid_view_outlined),
      (2, 'Wishlist', Icons.favorite_border_rounded),
      (3, 'Cart', Icons.shopping_cart_outlined),
      (4, 'Profile', Icons.person_outline_rounded),
    ];

    return PreferredSize(
      preferredSize: const Size.fromHeight(72),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: PnWebFrame(
          maxWidth: 1240,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _switchTab(0),
                  child: const MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: PnBrandLogo(scale: 0.94),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: navItems.map((entry) {
                        final (idx, label, icon) = entry;
                        final active = _tabIndex == idx;
                        final badge = idx == 3 ? cartCount : 0;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () => _switchTab(idx),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: active ? PnColors.pinkSoft : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    icon,
                                    size: 18,
                                    color: active ? PnColors.pinkVibrant : PnColors.dark,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                      color: active ? PnColors.pinkVibrant : PnColors.dark,
                                    ),
                                  ),
                                  if (badge > 0) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: PnColors.pinkVibrant,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '$badge',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Quick Website Search Pill
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SearchResultsScreen(
                          store: widget.store,
                          initialQuery: 'T-shirt',
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 210,
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: PnColors.cardGray,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search_rounded, size: 18, color: PnColors.muted),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Search clothes...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, color: PnColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Admin Panel Shortcut on Desktop Website
                if (widget.store.isAdmin) ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AdminDashboardScreen(store: widget.store)),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PnColors.pinkVibrant,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    icon: const Icon(Icons.admin_panel_settings_rounded, size: 17),
                    label: const Text('Admin', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  ),
                  const SizedBox(width: 8),
                ],
                // Notifications Bell
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NotificationsScreen(store: widget.store),
                      ),
                    );
                  },
                  icon: Badge(
                    isLabelVisible: unreadCount > 0,
                    backgroundColor: PnColors.pinkVibrant,
                    label: Text('$unreadCount'),
                    child: const Icon(Icons.notifications_none_rounded, color: PnColors.dark),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    final cartCount = widget.store.totalCartBadgeCount;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
              _navItem(1, Icons.grid_view_rounded, Icons.grid_view_outlined, 'Category'),
              _navItem(2, Icons.favorite_rounded, Icons.favorite_border_rounded, 'Wishlist'),
              _navItem(3, Icons.shopping_cart_rounded, Icons.shopping_cart_outlined, 'Cart', badge: cartCount),
              _navItem(4, Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData activeIcon, IconData inactiveIcon, String label, {int badge = 0}) {
    final selected = _tabIndex == index;
    final color = selected ? PnColors.pinkVibrant : PnColors.dark;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _switchTab(index),
      child: SizedBox(
        width: 66,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? activeIcon : inactiveIcon, color: color, size: 25),
                if (badge > 0)
                  Positioned(
                    top: -5,
                    right: -9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      decoration: const BoxDecoration(
                        color: PnColors.pinkVibrant,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 1 (`223402.png`): Home Screen (Responsive across Mobile, Tablet, and Desktop Website)
class _HomeTab extends StatefulWidget {
  final PnStore store;
  final ValueChanged<int> onSwitchTab;

  const _HomeTab({required this.store, required this.onSwitchTab});

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final PageController _bannerCtrl = PageController();
  int _bannerIdx = 1;
  Timer? _bannerTimer;
  String _hotSort = 'Popular';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_bannerCtrl.hasClients) {
        _bannerCtrl.jumpToPage(1);
      }
    });
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerCtrl.hasClients) return;
      final next = (_bannerIdx + 1) % 3;
      _bannerCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerCtrl.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final opts = ['Popular', 'Price: Low to High', 'Price: High to Low', 'Biggest Discount'];
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter & Sort Hot Deals',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PnColors.dark),
              ),
              const SizedBox(height: 12),
              ...opts.map(
                (o) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    o,
                    style: TextStyle(
                      fontWeight: _hotSort == o ? FontWeight.w800 : FontWeight.w500,
                      color: _hotSort == o ? PnColors.pinkVibrant : PnColors.dark,
                    ),
                  ),
                  trailing: _hotSort == o
                      ? const Icon(Icons.check_circle_rounded, color: PnColors.pinkVibrant)
                      : null,
                  onTap: () {
                    setState(() => _hotSort = o);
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
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 900;
    final unreadCount = widget.store.unreadNotificationCount;
    final cartCount = widget.store.totalCartBadgeCount;
    final popularCats = isDesktop
        ? widget.store.categories
        : widget.store.categories.take(4).toList();
    final hotDeals = List<ProductModel>.from(widget.store.hotDealProducts);

    if (_hotSort == 'Price: Low to High') {
      hotDeals.sort((a, b) => a.price.compareTo(b.price));
    } else if (_hotSort == 'Price: High to Low') {
      hotDeals.sort((a, b) => b.price.compareTo(a.price));
    } else if (_hotSort == 'Biggest Discount') {
      hotDeals.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    }

    final bannerHeight = isDesktop ? 285.0 : (screenWidth >= 620 ? 235.0 : 196.0);
    final cols = PnResponsive.productColumns(screenWidth.clamp(0, 1200));
    final aspect = PnResponsive.productAspectRatio(screenWidth.clamp(0, 1200));

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.22, 0.22],
          colors: [PnColors.pinkHeaderTop, Colors.white, PnColors.bg],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: PnWebFrame(
          maxWidth: 1200,
          child: CustomScrollView(
            slivers: [
              // Mobile/Tablet Header + Search Bar (Desktop uses top web navbar, plus filter bar)
              if (!isDesktop)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const PnBrandLogo(scale: 0.96),
                            const Spacer(),
                            _headerIconButton(
                              icon: Icons.notifications_none_rounded,
                              badge: unreadCount,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => NotificationsScreen(store: widget.store),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 10),
                            _headerIconButton(
                              icon: Icons.shopping_cart_outlined,
                              badge: cartCount,
                              onTap: () => widget.onSwitchTab(3),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildSearchAndFilterBar(),
                      ],
                    ),
                  ),
                )
              else
                const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // Hero Streetwear Banner Carousel (Dynamic from Store - Editable by Admin)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 16),
                  child: Builder(
                    builder: (context) {
                      final banners = widget.store.homeBanners;
                      final safeIdx = _bannerIdx.clamp(0, banners.isEmpty ? 0 : banners.length - 1);
                      final currentBanner = banners.isNotEmpty ? banners[safeIdx] : null;
                      const gradients = [
                        [Color(0xFF1F1135), Color(0xFF831843)],
                        [Color(0xFF3B0764), Color(0xFFBE185D)],
                        [Color(0xFF1E293B), Color(0xFF9D174D)],
                      ];
                      return SizedBox(
                        height: bannerHeight,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(isDesktop ? 24 : 18),
                          child: Stack(
                            children: [
                              PageView.builder(
                                controller: _bannerCtrl,
                                itemCount: banners.length,
                                onPageChanged: (i) => setState(() => _bannerIdx = i),
                                itemBuilder: (context, idx) {
                                  final b = banners[idx];
                                  if (b.isFullImage) {
                                    return GestureDetector(
                                      onTap: () => widget.onSwitchTab(1),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          PnAssetImage(
                                            path: b.imageAsset,
                                            width: double.infinity,
                                            height: bannerHeight,
                                            fit: BoxFit.cover,
                                          ),
                                          if (b.imageAsset != 'assets/images/hero_banner.png')
                                            Container(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.centerLeft,
                                                  end: Alignment.centerRight,
                                                  colors: [
                                                    Colors.black.withValues(alpha: 0.72),
                                                    Colors.black.withValues(alpha: 0.32),
                                                    Colors.transparent,
                                                  ],
                                                  stops: const [0.0, 0.55, 1.0],
                                                ),
                                              ),
                                              padding: EdgeInsets.fromLTRB(
                                                isDesktop ? 32 : 18,
                                                16,
                                                isDesktop ? 160 : 90,
                                                isDesktop ? 82 : 66,
                                              ),
                                              alignment: Alignment.centerLeft,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  if (b.tag.isNotEmpty) ...[
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 9,
                                                        vertical: 3,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: PnColors.pinkVibrant.withValues(alpha: 0.9),
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: Text(
                                                        b.tag,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 9.5,
                                                          fontWeight: FontWeight.w800,
                                                          letterSpacing: 0.6,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
                                                  ],
                                                  Text(
                                                    b.title,
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: isDesktop ? 28 : 21,
                                                      fontWeight: FontWeight.w900,
                                                      height: 1.08,
                                                      shadows: const [
                                                        Shadow(
                                                          color: Colors.black45,
                                                          blurRadius: 8,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  if (b.subtitle.isNotEmpty) ...[
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      b.subtitle,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color: Colors.white.withValues(alpha: 0.92),
                                                        fontSize: isDesktop ? 14 : 12,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  }
                                  return _buildPromoSlide(
                                    title: b.title,
                                    sub: b.subtitle,
                                    asset: b.imageAsset,
                                    darkGradient: gradients[idx % gradients.length],
                                    isDesktop: isDesktop,
                                  );
                                },
                              ),
                              if (currentBanner == null || currentBanner.imageAsset != 'assets/images/hero_banner.png')
                                Positioned(
                                  left: isDesktop ? 32 : 18,
                                  bottom: isDesktop ? 32 : 24,
                                  child: GestureDetector(
                                    onTap: () => widget.onSwitchTab(1),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: PnColors.pinkVibrant,
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Shop Now',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                            ),
                                          ),
                                          SizedBox(width: 6),
                                          Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              if (banners.length > 1)
                                Positioned(
                                  bottom: 12,
                                  left: 0,
                                  right: 0,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(banners.length, (i) {
                                      final active = i == safeIdx;
                                      return Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 4),
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: active ? PnColors.pinkVibrant : Colors.white,
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Active Promotions Strip (Managed by Admin)
              if (widget.store.activePromotions.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(isDesktop ? 24 : 16, 14, isDesktop ? 24 : 16, 0),
                    child: SizedBox(
                      height: 76,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.store.activePromotions.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, idx) {
                          final promo = widget.store.activePromotions[idx];
                          final isApplied = widget.store.appliedPromo?.id == promo.id;
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              widget.store.applyPromoCode(promo.code);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Promo "${promo.code}" (-${promo.discountPercent}%) applied to checkout!',
                                  ),
                                  backgroundColor: PnColors.pinkVibrant,
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            child: Container(
                              width: 268,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isApplied
                                      ? const [Color(0xFFF46293), Color(0xFFD81B60)]
                                      : const [Color(0xFFFFF0F5), Color(0xFFFFE4EE)],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: PnColors.pinkVibrant.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isApplied
                                          ? Colors.white.withValues(alpha: 0.2)
                                          : PnColors.pinkVibrant,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '-${promo.discountPercent}%',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          promo.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                            color: isApplied ? Colors.white : PnColors.dark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isApplied ? 'Applied • ${promo.code}' : 'Tap to use: ${promo.code}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: isApplied
                                                ? Colors.white.withValues(alpha: 0.9)
                                                : PnColors.pinkVibrant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

              // Popular Categories Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(isDesktop ? 24 : 16, 22, isDesktop ? 24 : 16, 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Popular Categories',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isDesktop ? 21 : 18,
                                fontWeight: FontWeight.w900,
                                color: PnColors.dark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => widget.onSwitchTab(1),
                            child: const Row(
                              children: [
                                Text(
                                  'See All',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: PnColors.dark,
                                  ),
                                ),
                                SizedBox(width: 2),
                                Icon(Icons.chevron_right_rounded, size: 19, color: PnColors.dark),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: popularCats.map((cat) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CategoryProductsScreen(
                                        store: widget.store,
                                        category: cat,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  children: [
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 110, maxHeight: 110),
                                      child: AspectRatio(
                                        aspectRatio: 1,
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF9E2EE),
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                          child: PnAssetImage(
                                            path: cat.iconAsset,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      cat.shortHomeName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: PnColors.dark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              // Hot Deals Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(isDesktop ? 24 : 16, 10, isDesktop ? 24 : 16, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded, color: PnColors.pinkVibrant, size: 24),
                      const SizedBox(width: 6),
                      Text(
                        'Hot Deals',
                        style: TextStyle(
                          fontSize: isDesktop ? 21 : 18.5,
                          fontWeight: FontWeight.w900,
                          color: PnColors.dark,
                        ),
                      ),
                      const Spacer(),
                      if (isDesktop) ...[
                        TextButton.icon(
                          onPressed: _openFilterSheet,
                          icon: const Icon(Icons.tune_rounded, size: 17, color: PnColors.dark),
                          label: Text(
                            'Sort: $_hotSort',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: PnColors.dark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SearchResultsScreen(
                                store: widget.store,
                                initialQuery: '',
                              ),
                            ),
                          );
                        },
                        child: const Row(
                          children: [
                            Text(
                              'See All',
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: PnColors.dark),
                            ),
                            SizedBox(width: 2),
                            Icon(Icons.chevron_right_rounded, size: 19, color: PnColors.dark),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Hot Deals Responsive Multi-Column Grid (2 on mobile, 3 on tablet, 4 on desktop)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(isDesktop ? 24 : 16, 0, isDesktop ? 24 : 16, 28),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: aspect,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = hotDeals[index];
                      return PnProductCard(
                        product: product,
                        isWishlisted: widget.store.isWishlisted(product.id),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(
                                store: widget.store,
                                product: product,
                              ),
                            ),
                          );
                        },
                        onToggleWishlist: () => widget.store.toggleWishlist(product.id),
                        onQuickAddCart: () {
                          widget.store.addToCart(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Added "${product.name}" to cart'),
                              duration: const Duration(milliseconds: 1100),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                    childCount: hotDeals.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchResultsScreen(
                    store: widget.store,
                    initialQuery: 'T-shirt',
                  ),
                ),
              );
            },
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F2F6),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search_rounded, color: PnColors.dark, size: 22),
                  SizedBox(width: 10),
                  Text(
                    'Search clothes...',
                    style: TextStyle(fontSize: 14.5, color: PnColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: _openFilterSheet,
          child: Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.tune_rounded, color: PnColors.dark, size: 22),
          ),
        ),
      ],
    );
  }

  Widget _buildPromoSlide({
    required String title,
    required String sub,
    required String asset,
    required List<Color> darkGradient,
    required bool isDesktop,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: darkGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(isDesktop ? 34 : 20, 20, 20, 20),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isDesktop ? 30 : 21,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sub,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: isDesktop ? 15 : 12,
                  ),
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: PnAssetImage(path: asset, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required int badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: PnColors.dark, size: 22),
          ),
          if (badge > 0)
            Positioned(
              top: -3,
              right: -3,
              child: Container(
                constraints: const BoxConstraints(minWidth: 19, minHeight: 19),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: const BoxDecoration(
                  color: PnColors.pinkVibrant,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Screen 2 (`223414.png`): Categories Tab (Responsive 2 / 3 / 4 columns)
class _CategoriesTab extends StatefulWidget {
  final PnStore store;
  final VoidCallback onBackHome;

  const _CategoriesTab({required this.store, required this.onBackHome});

  @override
  State<_CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<_CategoriesTab> {
  String _group = 'All';
  static const _groups = ['All', 'Men', 'Women', 'Accessories'];

  @override
  Widget build(BuildContext context) {
    final isDesktop = PnResponsive.isDesktop(context);
    final cats = widget.store.categories.where((c) {
      if (_group == 'All') return true;
      return c.group == _group;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: isDesktop
          ? null
          : AppBar(
              leading: IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 28),
                onPressed: widget.onBackHome,
              ),
              title: const Text('Categories'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.search_rounded, size: 24),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SearchResultsScreen(store: widget.store, initialQuery: 'T-shirt'),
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
            final cols = PnResponsive.categoryColumns(constraints.maxWidth);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 24, 24, 10),
                    child: Text(
                      'Shop by Categories',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: PnColors.dark),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(isDesktop ? 24 : 16, 6, isDesktop ? 24 : 16, 14),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _groups.map((g) {
                        final active = _group == g;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: () => setState(() => _group = g),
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
                                g,
                                style: TextStyle(
                                  fontSize: 13.5,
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
                  child: GridView.builder(
                    padding: EdgeInsets.fromLTRB(isDesktop ? 24 : 16, 4, isDesktop ? 24 : 16, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.05,
                    ),
                    itemCount: cats.length,
                    itemBuilder: (context, idx) {
                      final cat = cats[idx];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CategoryProductsScreen(
                                store: widget.store,
                                category: cat,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: PnColors.cardGray,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: PnAssetImage(path: cat.iconAsset, fit: BoxFit.contain),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                cat.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: PnColors.dark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '(${cat.itemCount})',
                                style: const TextStyle(fontSize: 12.5, color: PnColors.muted),
                              ),
                            ],
                          ),
                        ),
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
  }
}

/// Screen 12 (`223630.png`): Wishlist Tab (Responsive 2 / 3 / 4 columns)
class _WishlistTab extends StatelessWidget {
  final PnStore store;
  const _WishlistTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final isDesktop = PnResponsive.isDesktop(context);
    final items = store.wishlistedProducts;
    return Scaffold(
      backgroundColor: PnColors.bg,
      appBar: isDesktop ? null : AppBar(title: const Text('Wishlist')),
      body: PnWebFrame(
        maxWidth: 1180,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cols = PnResponsive.productColumns(constraints.maxWidth);
            final aspect = PnResponsive.productAspectRatio(constraints.maxWidth);
            final hPad = isDesktop ? 24.0 : 16.0;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, isDesktop ? 24 : 14, hPad, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Saved styles',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: PnColors.dark),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9D0E0),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${items.length} saved',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: PnColors.dark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (items.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: aspect,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, idx) {
                          final p = items[idx];
                          return PnProductCard(
                            product: p,
                            isWishlisted: true,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(store: store, product: p),
                                ),
                              );
                            },
                            onToggleWishlist: () => store.toggleWishlist(p.id),
                            onQuickAddCart: () {
                              store.addToCart(p);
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
                        childCount: items.length,
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(hPad),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: PnColors.pinkSoft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.favorite_border_rounded, color: PnColors.dark, size: 22),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Tap the heart on any item to save it here for later.',
                              style: TextStyle(fontSize: 13.5, color: PnColors.dark, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Screen 5 (`223458.png`): Cart Tab (2-column split on Desktop Website, Figma vertical layout on Mobile)
class _CartTab extends StatelessWidget {
  final PnStore store;
  final VoidCallback onBackHome;

  const _CartTab({required this.store, required this.onBackHome});

  @override
  Widget build(BuildContext context) {
    final isDesktop = PnResponsive.isDesktop(context);
    final items = store.cartItems;
    final selectedCount = store.selectedCartItemsCount;
    final subtotal = store.cartSubtotal;

    return Scaffold(
      backgroundColor: isDesktop ? PnColors.bg : Colors.white,
      appBar: isDesktop
          ? null
          : AppBar(
              leading: IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 28),
                onPressed: onBackHome,
              ),
              title: const Text('Cart'),
              actions: [
                if (items.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 24),
                    onPressed: store.clearSelectedCart,
                  ),
                const SizedBox(width: 4),
              ],
            ),
      body: items.isEmpty
          ? _buildEmptyCart()
          : isDesktop
              ? PnWebFrame(
                  maxWidth: 1140,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Shopping Cart',
                              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: PnColors.dark),
                            ),
                            TextButton.icon(
                              onPressed: store.clearSelectedCart,
                              icon: const Icon(Icons.delete_outline_rounded, size: 19, color: PnColors.muted),
                              label: const Text('Remove selected', style: TextStyle(color: PnColors.muted)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 7,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: PnColors.borderGray),
                                  ),
                                  child: _buildItemsList(),
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 4,
                                child: Container(
                                  padding: const EdgeInsets.all(22),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: PnColors.borderGray),
                                  ),
                                  child: _buildSummaryFooter(context, selectedCount, subtotal),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(child: _buildItemsList()),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: PnColors.borderGray.withValues(alpha: 0.9))),
                      ),
                      child: _buildSummaryFooter(context, selectedCount, subtotal),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: const BoxDecoration(
              color: PnColors.pinkSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shopping_cart_outlined, color: PnColors.pinkVibrant, size: 34),
          ),
          const SizedBox(height: 16),
          const Text(
            'Your cart is empty',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: PnColors.dark),
          ),
          const SizedBox(height: 6),
          const Text(
            'Explore our latest styles and add items to your cart.',
            style: TextStyle(fontSize: 13.5, color: PnColors.muted),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: onBackHome,
            style: ElevatedButton.styleFrom(
              backgroundColor: PnColors.pinkVibrant,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: const Text('Start Shopping', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    final items = store.cartItems;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Divider(height: 1, color: PnColors.borderGray),
      ),
      itemBuilder: (context, idx) {
        final entry = items[idx];
        final p = entry.product;
        final liked = store.isWishlisted(p.id);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => store.toggleCartSelection(entry.id),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: entry.isSelected ? PnColors.pinkVibrant : Colors.white,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: entry.isSelected ? PnColors.pinkVibrant : PnColors.lightMuted,
                    width: 1.6,
                  ),
                ),
                child: entry.isSelected
                    ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 96,
              height: 122,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: PnColors.cardGray,
                borderRadius: BorderRadius.circular(16),
              ),
              child: PnAssetImage(path: p.imageAsset, fit: BoxFit.contain),
            ),
            const SizedBox(width: 14),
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
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: PnColors.dark,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => store.toggleWishlist(p.id),
                        child: Icon(
                          liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: liked ? PnColors.pinkVibrant : PnColors.dark,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Color: ${entry.selectedColor}  |  Size: ${entry.selectedSize}',
                    style: const TextStyle(fontSize: 13, color: PnColors.muted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '\$${p.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: PnColors.pinkVibrant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (p.originalPrice > p.price)
                        Text(
                          '\$${p.originalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: PnColors.lightMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 38,
                    decoration: BoxDecoration(
                      color: PnColors.cardGray,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => store.updateCartQuantity(entry.id, -1),
                          icon: const Icon(Icons.remove_rounded, size: 17),
                        ),
                        Container(
                          width: 44,
                          height: 38,
                          color: Colors.white,
                          alignment: Alignment.center,
                          child: Text(
                            '${entry.quantity}',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: PnColors.dark,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => store.updateCartQuantity(entry.id, 1),
                          icon: const Icon(Icons.add_rounded, size: 17),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryFooter(BuildContext context, int selectedCount, double subtotal) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Text(
              'Total ',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PnColors.dark),
            ),
            Text(
              '($selectedCount items)',
              style: const TextStyle(fontSize: 14.5, color: PnColors.dark),
            ),
            const Spacer(),
            Text(
              '\$${subtotal.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: PnColors.pinkVibrant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: selectedCount == 0
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CheckoutScreen(store: store)),
                    );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: PnColors.pinkVibrant,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Checkout',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Screen 13 (`223530.png`): Profile Tab (Centered cleanly on Desktop Website, full-bleed on Mobile)
class _ProfileTab extends StatelessWidget {
  final PnStore store;
  final ValueChanged<int> onSwitchTab;

  const _ProfileTab({required this.store, required this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    final isDesktop = PnResponsive.isDesktop(context);
    final unread = store.unreadNotificationCount;
    return Scaffold(
      backgroundColor: PnColors.bg,
      body: PnWebFrame(
        maxWidth: 720,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 24 : 0),
          child: Column(
            children: [
              // Soft Pink Curved Top Profile Header
              Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 0),
                padding: const EdgeInsets.only(bottom: 28),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFBCFE8),
                      Color(0xFFFDE8F1),
                    ],
                  ),
                  borderRadius: isDesktop
                      ? BorderRadius.circular(28)
                      : const BorderRadius.only(bottomRight: Radius.circular(42)),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 4),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            icon: const Icon(Icons.settings_outlined, color: PnColors.dark, size: 26),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => MyAddressScreen(store: store)),
                              );
                            },
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: PnColors.pinkVibrant.withValues(alpha: 0.16),
                                    blurRadius: 14,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/avatar.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          store.userName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 23,
                                            fontWeight: FontWeight.w900,
                                            color: PnColors.dark,
                                          ),
                                        ),
                                      ),
                                      if (store.isAdmin) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: PnColors.pinkVibrant,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Text(
                                            'ADMIN',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    store.userEmail,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: PnColors.dark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Rounded White Menu Card
              Transform.translate(
                offset: Offset(0, isDesktop ? 16 : -14),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      if (store.isAdmin) ...[
                        _menuTile(
                          icon: Icons.admin_panel_settings_rounded,
                          title: 'Admin Dashboard',
                          badgeText: 'ADMIN',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => AdminDashboardScreen(store: store)),
                            );
                          },
                        ),
                        _divider(),
                      ],
                      _menuTile(
                        icon: Icons.manage_accounts_rounded,
                        title: 'Edit Profile & Password',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => EditProfilePasswordScreen(store: store)),
                        ),
                      ),
                      _divider(),
                      _menuTile(
                        icon: Icons.assignment_outlined,
                        title: 'My Orders',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => MyOrdersScreen(store: store)),
                        ),
                      ),
                      _divider(),
                      _menuTile(
                        icon: Icons.favorite_border_rounded,
                        title: 'My Wishlist',
                        onTap: () => onSwitchTab(2),
                      ),
                      _divider(),
                      _menuTile(
                        icon: Icons.location_on_outlined,
                        title: 'My Address',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => MyAddressScreen(store: store)),
                        ),
                      ),
                      _divider(),
                      _menuTile(
                        icon: Icons.credit_card_rounded,
                        title: 'Payment Methods',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => PaymentMethodsScreen(store: store)),
                        ),
                      ),
                      _divider(),
                      _menuTile(
                        icon: Icons.notifications_none_rounded,
                        title: 'Notifications',
                        badge: unread,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => NotificationsScreen(store: store)),
                        ),
                      ),
                      _divider(),
                      _menuTile(
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => HelpSupportScreen(store: store)),
                        ),
                      ),
                      _divider(),
                      _menuTile(
                        icon: Icons.info_outline_rounded,
                        title: 'About PN Fashion',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AboutPnFashionScreen(
                              store: store,
                              onShopByCategory: () => onSwitchTab(1),
                            ),
                          ),
                        ),
                      ),
                      _divider(),
                      _menuTile(
                        icon: Icons.logout_rounded,
                        title: 'Log Out',
                        onTap: () {
                          store.logOut();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (isDesktop) const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String title,
    int badge = 0,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
        child: Row(
          children: [
            Icon(icon, color: badgeText != null ? PnColors.pinkVibrant : PnColors.dark, size: 23),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: PnColors.dark,
                ),
              ),
            ),
            if (badgeText != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: PnColors.pinkSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    color: PnColors.pinkVibrant,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (badge > 0) ...[
              Container(
                width: 23,
                height: 23,
                decoration: const BoxDecoration(
                  color: PnColors.pinkVibrant,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            const Icon(Icons.chevron_right_rounded, color: PnColors.muted, size: 21),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Divider(
        height: 1,
        indent: 20,
        endIndent: 20,
        color: PnColors.borderGray.withValues(alpha: 0.7),
      );
}
