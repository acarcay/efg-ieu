import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  setUpAll(setUpTestEnvironment);

  testWidgets('switching tabs shows the matching screen', (tester) async {
    await pumpApp(tester);
    await logIn(tester);

    Finder navLabel(String label) =>
        find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

    await tester.tap(navLabel('Görevler'));
    await tester.pumpAndSettle();
    expect(find.text('Görevlerim'), findsWidgets);

    await tester.tap(navLabel('Takımlar'));
    await tester.pumpAndSettle();
    expect(find.text('Yazılım takımını aç'), findsOneWidget);
  });
}
