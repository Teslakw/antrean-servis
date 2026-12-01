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

  testWidgets('onboarding selesai setelah tiga halaman', (tester) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingScreen(onFinished: () => finished = true),
      ),
    );

    expect(find.text('Selamat datang\ndi Brave Service'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Data tetap\ndi perangkat'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Kabar saat\naplikasi aktif'), findsOneWidget);

    await tester.tap(find.text('Mulai'));
    expect(finished, isTrue);
  });

  testWidgets('onboarding bisa dilewati', (tester) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingScreen(onFinished: () => finished = true),
      ),
    );

    await tester.tap(find.text('Lewati'));
    expect(finished, isTrue);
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
        home: OnboardingScreen(onFinished: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
