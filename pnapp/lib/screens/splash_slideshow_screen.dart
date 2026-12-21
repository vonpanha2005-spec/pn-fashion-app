import 'dart:async';
import 'package:flutter/material.dart';
import '../models/pn_models.dart';
import '../theme/pn_theme.dart';

class SplashSlideshowScreen extends StatefulWidget {
  final VoidCallback onFinished;
  final List<SlideBannerModel>? slides;

  const SplashSlideshowScreen({
    super.key,
    required this.onFinished,
    this.slides,
  });

  @override
  State<SplashSlideshowScreen> createState() => _SplashSlideshowScreenState();
}

class _SplashSlideshowScreenState extends State<SplashSlideshowScreen>
    with SingleTickerProviderStateMixin {
  int _slideIndex = 0;
  Timer? _slideTimer;
  Timer? _finishTimer;
  late final AnimationController _progressController;

  static const _defaultSlides = [
    SlideBannerModel(
      id: 1,
      tag: 'PN-FASHION • 2026',
      title: 'Wear Your Style\nEvery Single Day',
      subtitle: 'Trendy streetwear, oversized tees & fresh outfits made for you.',
      imageAsset: 'assets/images/intro_slide_1.jpg',
    ),
    SlideBannerModel(
      id: 2,
      tag: 'HOT DEALS • UP TO 25% OFF',
      title: 'Curated Fits &\nEveryday Essentials',
      subtitle: 'Mix hoodies, sneakers, watches & shades with free shipping from \$30.',
      imageAsset: 'assets/images/intro_slide_2.jpg',
    ),
    SlideBannerModel(
      id: 3,
      tag: 'FAST & EASY SHOPPING',
      title: 'Pay Smoothly,\nDelivered to You',
      subtitle: 'Checkout easily with ABA, Wing or COD and track every order live.',
      imageAsset: 'assets/images/intro_slide_3.jpg',
    ),
  ];

  static const _accentColors = [
    Color(0xFFFDE8F1),
    Color(0xFFFCE4EC),
    Color(0xFFFFEEF4),
  ];

  List<SlideBannerModel> get _activeSlides =>
      (widget.slides != null && widget.slides!.isNotEmpty) ? widget.slides! : _defaultSlides;

  @override
  void initState() {
    super.initState();
    final count = _activeSlides.length;
    final totalMs = (count * 950).clamp(2400, 4800);
    final perSlideMs = (totalMs / count).round();

    _progressController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs - 50),
    )..forward();

    if (count > 1) {
      _slideTimer = Timer.periodic(Duration(milliseconds: perSlideMs), (t) {
        if (!mounted) return;
        if (_slideIndex < count - 1) {
          setState(() => _slideIndex++);
        }
      });
    }

    _finishTimer = Timer(Duration(milliseconds: totalMs), () {
      if (mounted) {
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _slideTimer?.cancel();
    _finishTimer?.cancel();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = _activeSlides;
    final safeIdx = _slideIndex.clamp(0, slides.length - 1);
    final slide = slides[safeIdx];
    final accentBg = _accentColors[safeIdx % _accentColors.length];
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              PnColors.pinkHeaderTop,
              Colors.white,
              Color(0xFFFFF5F8),
            ],
          ),
        ),
        child: SafeArea(
          child: PnWebFrame(
            maxWidth: 560,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                // Top brand row + Skip pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const PnBrandLogo(scale: 0.92),
                    TextButton(
                      onPressed: widget.onFinished,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.85),
                        foregroundColor: PnColors.dark,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Animated Slide Showcase Card
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.94, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey<int>(_slideIndex),
                    children: [
                      Container(
                        width: 248,
                        height: 248,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PnColors.pinkVibrant.withValues(alpha: 0.28),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: PnColors.pinkVibrant.withValues(alpha: 0.2),
                              blurRadius: 32,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: accentBg,
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: PnAssetImage(
                              path: slide.imageAsset,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: PnColors.pinkBadgeBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          slide.tag,
                          style: const TextStyle(
                            color: PnColors.pinkVibrant,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          color: PnColors.dark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        slide.subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: PnColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Dots + smooth 2.8s progress bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(slides.length, (i) {
                    final active = i == safeIdx;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? PnColors.pinkVibrant
                            : PnColors.pinkVibrant.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _progressController,
                  builder: (context, _) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progressController.value,
                        minHeight: 4,
                        backgroundColor: PnColors.pinkBadgeBg,
                        valueColor: const AlwaysStoppedAnimation<Color>(PnColors.pinkVibrant),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}
