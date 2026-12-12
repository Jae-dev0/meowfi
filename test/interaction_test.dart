import 'package:flutter_test/flutter_test.dart';
import 'package:mercusys_manager/app.dart';
import 'package:mercusys_manager/core/ui.dart';

Future<void> _startDemo(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(const MercusysManagerApp());
  await tester.pumpAndSettle();

  final demoButton = find.text('Explore with demo data');
  await tester.ensureVisible(demoButton);
  await tester.pumpAndSettle();
  await tester.tap(demoButton);
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    160,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('settings, remote, and network screens hold at 2x text',
      (tester) async {
    await _startDemo(tester);

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Appearance'));
    expect(find.text('Appearance'), findsOneWidget);

    await _scrollTo(tester, find.text('Remote access'));
    await tester.tap(find.text('Remote access'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Do not expose the admin page'));
    expect(find.text('Do not expose the admin page'), findsOneWidget);
    await _scrollTo(tester, find.text('A route back to the router'));
    expect(find.text('A route back to the router'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Network details'));
    await tester.tap(find.text('Network details'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('DHCP leases'));
    expect(find.text('DHCP leases'), findsOneWidget);
    await _scrollTo(tester, find.text('Pixel 8'));
    expect(find.text('Pixel 8'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Reboot router'));
    expect(find.text('Reboot router'), findsOneWidget);
    await _scrollTo(tester, find.text('Credentials'));
    expect(find.text('Not stored in this build'), findsOneWidget);
  });

  testWidgets('wifi edit sheet saves an SSID at 2x text', (tester) async {
    await _startDemo(tester);

    await tester.tap(find.byIcon(Icons.wifi));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Edit 2.4 GHz'));
    await tester.tap(find.text('Edit 2.4 GHz'));
    await tester.pumpAndSettle();

    expect(find.text('Edit 2.4 GHz network'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'Casa Carl Slow',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Wi-Fi settings saved.'), findsOneWidget);
    expect(find.text('Casa Carl Slow'), findsOneWidget);
  });

  testWidgets('device details and block flow work at 2x text',
      (tester) async {
    await _startDemo(tester);

    await tester.tap(find.byIcon(Icons.devices_outlined));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Pixel 8'));
    await tester.tap(find.text('Pixel 8'));
    await tester.pumpAndSettle();
    expect(find.text('IP address'), findsOneWidget);
    expect(find.text('192.168.1.42'), findsOneWidget);

    await tester.ensureVisible(find.text('Block device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block device'));
    await tester.pumpAndSettle();
    expect(find.text('Block Pixel 8?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Block device'));
    await tester.pumpAndSettle();

    expect(find.text('Pixel 8 blocked.'), findsOneWidget);
  });
}
