import 'package:flutter_test/flutter_test.dart';
import 'package:mercusys_manager/app.dart';
import 'package:mercusys_manager/core/ui.dart';

Future<void> _startDemo(WidgetTester tester, {double textScale = 1.0}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(const MercusysManagerApp());
  await tester.pumpAndSettle();

  final demoButton = find.text('Explore with demo data');
  await tester.ensureVisible(demoButton);
  await tester.pumpAndSettle();
  await tester.tap(demoButton);
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

void main() {
  testWidgets('first run explains the check and offers the demo',
      (tester) async {
    await tester.pumpWidget(const MercusysManagerApp());
    await tester.pumpAndSettle();

    expect(find.text('Mercusys Manager'), findsOneWidget);
    expect(find.text('Check connection'), findsOneWidget);
    expect(find.text('Explore with demo data'), findsOneWidget);
  });

  testWidgets('demo opens the home network and navigates at 2x text',
      (tester) async {
    await _startDemo(tester, textScale: 2.0);

    expect(find.text('Internet is up'), findsOneWidget);
    expect(find.text('Home network'), findsOneWidget);
    expect(find.text('Demo data. Nothing is sent to a router.'), findsOneWidget);
    expect(find.byTooltip('Exit demo'), findsNothing);
    expect(find.text('Quick actions'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Controls'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Controls'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.wifi));
    await tester.pumpAndSettle();
    expect(find.text('Main networks'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.devices_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Search devices'), findsOneWidget);
  });

  testWidgets('guest Wi-Fi asks before disconnecting guests', (tester) async {
    await _startDemo(tester);

    await tester.scrollUntilVisible(
      find.text('Guest Wi-Fi'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Turn off the guest network?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Turn off'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Guest network turned off.'), findsOneWidget);
  });
}
