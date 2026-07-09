import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:netx/main.dart';

void main() {
  testWidgets('App renders NetX header and menus successfully', (WidgetTester tester) async {
    // Set a large screen size to ensure all slivers are rendered within the viewport
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // Verify that the title "NetX" is present
    expect(find.text('NetX'), findsOneWidget);

    // Verify that all menu entries are rendered
    expect(find.text('SPEED TEST'), findsOneWidget);
    expect(find.text('DEVICE SCANNER'), findsOneWidget);
    expect(find.text('APP SIMULATOR'), findsOneWidget);

    // Reset physical size after test
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
