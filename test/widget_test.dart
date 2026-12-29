import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moolai/presentation/screens/login_screen.dart';
import 'package:moolai/presentation/screens/main_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('clock ticks, then stops after logout', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'username': 'admin'});
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/geolocator'),
      (c) async => c.method == 'isLocationServiceEnabled' ? true : 2,
    );
    await tester.pumpWidget(const MaterialApp(home: MainScreen()));
    await tester.pump();
    String clock() => tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((t) => RegExp(r'\d\d:\d\d:\d\d$').hasMatch(t));
    final before = clock();
    // The clock reads real time, so let real time pass before the fake tick.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 1100)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(clock(), isNot(before));

    await tester.tap(find.byIcon(Icons.logout));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);
  });
}
