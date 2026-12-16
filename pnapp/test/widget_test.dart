import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pnapp/main.dart';

void main() {
  testWidgets('PN-Fashion Intro Slideshow -> Login Gate -> Home Screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PnFashionApp());

    // 1. Intro slideshow renders Skip button
    expect(find.text('Skip'), findsOneWidget);

    // 2. Wait 3 seconds for intro slideshow auto-transition -> Auth Gate (LoginScreen)
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    // 3. Enter credentials & Sign In enters the Home Screen
    await tester.enterText(find.byType(TextField).at(0), 'vonpanha@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Popular Categories'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Hot Deals'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Hot Deals'), findsOneWidget);
    expect(find.text('T-Shirt Los Angeles'), findsWidgets);
  });
}
