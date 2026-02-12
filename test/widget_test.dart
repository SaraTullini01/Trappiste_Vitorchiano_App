import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:monastero_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MonasteroApp());

    // Verify that the app launches
    expect(find.byType(MaterialApp), findsOneWidget);

    // Check for either the Mobile UI (Scaffold with BottomNavBar) OR the Web UI (Scaffold with Title)
    // Since unit tests run on the host OS (Windows/Linux/Mac), kIsWeb is false by default.
    // So we expect the Mobile UI.
    
    if (find.byType(BottomNavigationBar).evaluate().isNotEmpty) {
       // Mobile Path
       expect(find.byType(Scaffold), findsOneWidget);
       expect(find.text('Trappiste Vitorchiano'), findsOneWidget);
    } else {
       // Web Path (if we were running on web)
       expect(find.text('Benvenuto nell\'App Web'), findsOneWidget);
    }

  });
}
