import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/pn_models.dart';

/// Enables mouse drag + touch scrolling on Flutter Web carousels and lists
class PnAppScrollBehavior extends MaterialScrollBehavior {
  const PnAppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

/// Responsive breakpoints & adaptive helpers for Mobile, Tablet, and Website
class PnResponsive {
  static bool isDesktop(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;
  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 620 && w < 900;
  }

  static int productColumns(double width) {
    if (width >= 1180) return 4;
    if (width >= 760) return 3;
    return 2;
  }

  static double productAspectRatio(double width) {
    if (width >= 1180) return 0.72;
    if (width >= 760) return 0.70;
    return 0.68;
  }

  static int categoryColumns(double width) {
    if (width >= 960) return 4;
    if (width >= 640) return 3;
    return 2;
  }
}

/// Constrains wide Website pages cleanly to centered max-width while full-bleed on Mobile
class PnWebFrame extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const PnWebFrame({
    super.key,
    required this.child,
    this.maxWidth = 1200,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class PnColors {
  static const Color pink = Color(0xFFE91E63);
  static const Color pinkVibrant = Color(0xFFEC1C61);
  static const Color pinkDark = Color(0xFFC2185B);
  static const Color pinkSoft = Color(0xFFFDEBF2);
  static const Color pinkHeaderTop = Color(0xFFFCE6EF);
  static const Color pinkBadgeBg = Color(0xFFFCE4EE);
  static const Color bg = Color(0xFFFAFAFC);
  static const Color cardGray = Color(0xFFF3F3F7);
  static const Color borderGray = Color(0xFFE5E7EB);
  static const Color dark = Color(0xFF111827);
  static const Color muted = Color(0xFF6B7280);
  static const Color lightMuted = Color(0xFF9CA3AF);

  static const Color deliveredBg = Color(0xFFDCFCE7);
  static const Color deliveredText = Color(0xFF15803D);
  static const Color shippingBg = Color(0xFFDBEAFE);
  static const Color shippingText = Color(0xFF1D4ED8);
  static const Color pendingBg = Color(0xFFFEF3C7);
  static const Color pendingText = Color(0xFFB45309);
  static const Color starAmber = Color(0xFFF59E0B);
}

ThemeData buildPnTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: PnColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: PnColors.pinkVibrant,
      primary: PnColors.pinkVibrant,
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: PnColors.dark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: PnColors.dark,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// Custom Hanger SVG-style Logo matching Figma (`PN Fashion - Wear Your Style`)
class PnHangerIcon extends StatelessWidget {
  final double width;
  final double height;

  const PnHangerIcon({super.key, this.width = 52, this.height = 40});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _HangerPainter(),
    );
  }
}

class _HangerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final darkPaint = Paint()
      ..color = PnColors.dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.062
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pinkPaint = Paint()
      ..color = PnColors.pinkVibrant
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round;

    // Hook at top center
    final hookPath = Path()
      ..moveTo(w * 0.42, h * 0.25)
      ..arcToPoint(
        Offset(w * 0.56, h * 0.34),
        radius: Radius.circular(w * 0.10),
        clockwise: true,
      )
      ..quadraticBezierTo(w * 0.50, h * 0.41, w * 0.50, h * 0.45);
    canvas.drawPath(hookPath, darkPaint);

    // Triangle body with rounded left & right shoulders
    final bodyPath = Path()
      ..moveTo(w * 0.50, h * 0.45)
      ..lineTo(w * 0.11, h * 0.77)
      ..quadraticBezierTo(w * 0.05, h * 0.84, w * 0.13, h * 0.88)
      ..lineTo(w * 0.17, h * 0.88)
      ..moveTo(w * 0.50, h * 0.45)
      ..lineTo(w * 0.89, h * 0.77)
      ..quadraticBezierTo(w * 0.95, h * 0.84, w * 0.87, h * 0.88)
      ..lineTo(w * 0.83, h * 0.88);
    canvas.drawPath(bodyPath, darkPaint);

    // Signature Hot-Pink curved bottom bar
    final pinkCurve = Path()
      ..moveTo(w * 0.18, h * 0.88)
      ..quadraticBezierTo(w * 0.50, h * 0.70, w * 0.82, h * 0.88);
    canvas.drawPath(pinkCurve, pinkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PnBrandLogo extends StatelessWidget {
  final double scale;

  const PnBrandLogo({super.key, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PnHangerIcon(width: 50 * scale, height: 40 * scale),
        SizedBox(width: 8 * scale),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 22 * scale,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -0.4,
                ),
                children: const [
                  TextSpan(
                    text: 'PN ',
                    style: TextStyle(color: PnColors.pinkVibrant),
                  ),
                  TextSpan(
                    text: 'Fashion',
                    style: TextStyle(color: PnColors.dark),
                  ),
                ],
              ),
            ),
            Text(
              'Wear Your Style',
              style: TextStyle(
                fontSize: 10.5 * scale,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
                color: PnColors.dark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class PnBrandBannerCard extends StatelessWidget {
  const PnBrandBannerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: PnColors.pinkSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Center(child: PnBrandLogo(scale: 1.08)),
    );
  }
}

class PnAssetImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  const PnAssetImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    final file = File(path);
    if (path.isNotEmpty && file.existsSync()) {
      return Image.file(
        file,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: PnColors.cardGray,
      alignment: Alignment.center,
      child: const Icon(Icons.checkroom_rounded, color: PnColors.pinkVibrant, size: 32),
    );
  }
}

class PnPaymentBadge extends StatelessWidget {
  final String method;
  const PnPaymentBadge({super.key, required this.method});

  @override
  Widget build(BuildContext context) {
    if (method.contains('ABA')) {
      return Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFF005A8C),
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: const Text(
          "ABA'",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 10.5,
            letterSpacing: -0.3,
          ),
        ),
      );
    }
    if (method.contains('Wing')) {
      return Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFF8CC63F),
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: const Text(
          'Wing',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            fontSize: 10.5,
          ),
        ),
      );
    }
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF22C55E), width: 1.2),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.payments_rounded, color: Color(0xFF15803D), size: 19),
    );
  }
}

/// Reusable Product Card matching Home, Categories, Search Results, and Wishlist screens
class PnProductCard extends StatelessWidget {
  final ProductModel product;
  final bool isWishlisted;
  final bool showDiscountBadge;
  final VoidCallback onTap;
  final VoidCallback onToggleWishlist;
  final VoidCallback onQuickAddCart;

  const PnProductCard({
    super.key,
    required this.product,
    required this.isWishlisted,
    this.showDiscountBadge = true,
    required this.onTap,
    required this.onToggleWishlist,
    required this.onQuickAddCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.045),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: PnColors.cardGray,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: PnAssetImage(
                          path: product.imageAsset,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    if (showDiscountBadge && product.discountPercent > 0)
                      Positioned(
                        top: 9,
                        left: 9,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: PnColors.pinkVibrant,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '-${product.discountPercent}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onToggleWishlist,
                        child: Container(
                          width: 31,
                          height: 31,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Icon(
                            isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 18,
                            color: isWishlisted ? PnColors.pinkVibrant : PnColors.dark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 9, 10, 10),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: PnColors.dark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: PnColors.pinkVibrant,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (product.originalPrice > product.price)
                            Text(
                              '\$${product.originalPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: PnColors.lightMuted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: PnColors.starAmber, size: 15),
                          const SizedBox(width: 3),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: PnColors.dark,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '(${product.reviewCount})',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: PnColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: onQuickAddCart,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: PnColors.pinkVibrant,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
