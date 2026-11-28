import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:antrean_servis/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen selesai otomatis setelah animasi', (tester) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(onFinished: () => finished = true),
      ),
    );

    expect(find.text('Brave Service'), findsOneWidget);
    expect(find.text('Ketuk untuk lanjut'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump();
    expect(finished, isTrue);
  });

  testWidgets('SplashScreen bisa dilewati dengan ketuk', (tester) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(onFinished: () => finished = true),
      ),
    );

    await tester.tap(find.byType(SplashScreen));
    await tester.pump();

    expect(finished, isTrue);
  });
}
