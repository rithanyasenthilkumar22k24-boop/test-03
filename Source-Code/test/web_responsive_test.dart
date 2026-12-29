import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/firebase/firebase_config.dart';
import 'package:furry_adopt/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('App adapts between Chrome desktop (NavigationRail) and mobile (NavigationBar)',
      (tester) async {
    // Chrome Desktop viewport (1280x800 logical pixels)
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FurryAdoptApp());
    await tester.tap(find.text('Explore Dogs'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // Mobile browser / Android viewport (390x844 logical pixels)
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  test('FirebaseConfig handles Web and Android connectivity safely', () async {
    expect(FirebaseConfig.currentPlatformLabel, anyOf('android', 'web'));
    await FirebaseConfig.initialize();
    final connected = await FirebaseConfig.checkFirestoreConnectivity();
    expect(connected, isFalse);
  });
}
