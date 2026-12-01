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

    expect(find.text('Satu antrean,\nsemua terlihat'), findsOneWidget);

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
}
