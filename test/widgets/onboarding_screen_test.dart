import 'package:antrean_servis/core/settings_store.dart';
import 'package:antrean_servis/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('flag onboarding tersimpan setelah selesai', () async {
    SharedPreferences.setMockInitialValues({});
    final store = OnboardingStore();

    expect(await store.isCompleted(), isFalse);
    await store.markCompleted();
    expect(await store.isCompleted(), isTrue);
  });

  testWidgets('onboarding satu layar dan tombol lanjut', (tester) async {
    var continued = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingScreen(onContinue: () => continued = true),
      ),
    );

    expect(find.text('Selamat datang\ndi Brave Service'), findsOneWidget);
    expect(find.text('Lanjut'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);

    await tester.tap(find.text('Lanjut'));
    expect(continued, isTrue);
  });

  testWidgets('onboarding tidak overflow di 360 dan font 1,3',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: child!,
        ),
        home: OnboardingScreen(onContinue: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
