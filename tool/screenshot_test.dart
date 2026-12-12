import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mercusys_manager/app.dart';
import 'package:mercusys_manager/core/ui.dart';

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/tmp/opencode/flutter';
  final dir = Directory('$root/bin/cache/artifacts/material_fonts');
  if (!dir.existsSync()) return;

  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    var any = false;
    for (final name in files) {
      final file = File('${dir.path}/$name');
      if (!file.existsSync()) continue;
      any = true;
      final bytes = Uint8List.fromList(file.readAsBytesSync());
      loader.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
    }
    if (any) await loader.load();
  }

  await load('Roboto', [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]);
  await load('monospace', ['Roboto-Regular.ttf']);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

Future<void> _shoot(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );
}

Future<void> _scrollTo(
  WidgetTester tester,
  Finder finder, {
  double delta = 180,
}) async {
  await tester.scrollUntilVisible(
    finder,
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Future<void> _openDemo(WidgetTester tester) async {
  final demo = find.text('Explore with demo data');
  await tester.ensureVisible(demo);
  await tester.pumpAndSettle();
  await tester.tap(demo);
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

void main() {
  testWidgets('capture app screens', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MercusysManagerApp());
    await tester.pumpAndSettle();
    await _shoot(tester, '01-connect-light');

    await _openDemo(tester);
    await _shoot(tester, '02-overview-light');

    await tester.tap(find.byIcon(Icons.devices_outlined));
    await tester.pumpAndSettle();
    await _shoot(tester, '03-devices-light');

    await tester.tap(find.text('Pixel 8'));
    await tester.pumpAndSettle();
    await _shoot(tester, '04-device-details-light');
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.wifi));
    await tester.pumpAndSettle();
    await _shoot(tester, '05-wifi-light');

    await tester.tap(find.text('Edit 2.4 GHz'));
    await tester.pumpAndSettle();
    await _shoot(tester, '06-wifi-edit-light');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await _shoot(tester, '07-settings-light');

    await _scrollTo(tester, find.text('Network details'));
    await tester.tap(find.text('Network details'));
    await tester.pumpAndSettle();
    await _shoot(tester, '11-network-light');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Remote access'));
    await tester.tap(find.text('Remote access'));
    await tester.pumpAndSettle();
    await _shoot(tester, '12-remote-light');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Dark'), delta: -180);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await _shoot(tester, '08-settings-dark');

    await tester.tap(find.byIcon(Icons.space_dashboard_outlined));
    await tester.pumpAndSettle();
    await _shoot(tester, '09-overview-dark');

    await tester.tap(find.byIcon(Icons.wifi));
    await tester.pumpAndSettle();
    await _shoot(tester, '10-wifi-dark');
  });

  testWidgets('capture large text screens', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const MercusysManagerApp());
    await tester.pumpAndSettle();
    await _shoot(tester, '13-connect-large-text');

    await _openDemo(tester);
    await _shoot(tester, '14-overview-large-text');

    await tester.tap(find.byIcon(Icons.devices_outlined));
    await tester.pumpAndSettle();
    await _shoot(tester, '15-devices-large-text');

    await tester.tap(find.byIcon(Icons.wifi));
    await tester.pumpAndSettle();
    await _shoot(tester, '16-wifi-large-text');

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await _shoot(tester, '17-settings-large-text');
  });
}
