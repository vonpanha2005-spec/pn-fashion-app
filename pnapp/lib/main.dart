import 'package:flutter/material.dart';
import 'screens/account_screens.dart';
import 'screens/main_shell.dart';
import 'screens/splash_slideshow_screen.dart';
import 'services/pn_store.dart';
import 'theme/pn_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PnFashionApp());
}

class PnFashionApp extends StatefulWidget {
  const PnFashionApp({super.key});

  @override
  State<PnFashionApp> createState() => _PnFashionAppState();
}

class _PnFashionAppState extends State<PnFashionApp> {
  final PnStore _store = PnStore();
  bool _showIntroSlideshow = true;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PN-Fashion',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const PnAppScrollBehavior(),
      theme: buildPnTheme(),
      home: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          Widget child;
          if (_showIntroSlideshow) {
            child = SplashSlideshowScreen(
              key: const ValueKey('intro'),
              slides: _store.introSlides,
              onFinished: () {
                if (mounted) {
                  setState(() => _showIntroSlideshow = false);
                }
              },
            );
          } else if (!_store.isLoggedIn) {
            child = LoginScreen(
              key: const ValueKey('auth_gate'),
              store: _store,
              isAuthGate: true,
            );
          } else {
            child = MainShell(
              key: const ValueKey('main'),
              store: _store,
            );
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            child: child,
          );
        },
      ),
    );
  }
}
