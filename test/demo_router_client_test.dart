import 'package:flutter_test/flutter_test.dart';
import 'package:mercusys_manager/data/demo/demo_router_client.dart';
import 'package:mercusys_manager/domain/models/session.dart';
import 'package:mercusys_manager/domain/models/wifi_network.dart';

void main() {
  late DemoRouterClient client;

  setUp(() async {
    client = DemoRouterClient(latency: Duration.zero);
    await client.signIn(
      const RouterCredentials(username: 'demo', password: ''),
    );
  });

  tearDown(() => client.close());

  test('demo session is labelled as demo', () async {
    final snapshot = await client.loadSnapshot();
    expect(snapshot.status.firmware, contains('Demo'));
    expect(snapshot.devices, isNotEmpty);
    expect(snapshot.onlineCount, 6);
  });

  test('blocking a device removes it from online and unblocking restores it',
      () async {
    final before = await client.loadSnapshot();
    final target = before.devices.firstWhere((d) => d.name == 'Pixel 8');

    final blocked = await client.setDeviceBlocked(target.mac, true);
    final blockedTarget =
        blocked.devices.firstWhere((d) => d.mac == target.mac);
    expect(blockedTarget.blocked, isTrue);
    expect(blockedTarget.online, isFalse);
    expect(blocked.blockedDevices.length, before.blockedDevices.length + 1);

    final unblocked = await client.setDeviceBlocked(target.mac, false);
    final restored =
        unblocked.devices.firstWhere((d) => d.mac == target.mac);
    expect(restored.blocked, isFalse);
  });

  test('network edits and guest toggle are reflected in the snapshot', () async {
    final before = await client.loadSnapshot();
    final fiveGhz = before.networkFor(WifiBand.five)!;

    final updated = await client.updateNetwork(
      fiveGhz.copyWith(ssid: 'Casa Carl Fast', password: 'demo-new-pass'),
    );
    expect(updated.networkFor(WifiBand.five)!.ssid, 'Casa Carl Fast');

    final guest = before.guestNetwork!;
    final toggled = await client.setNetworkEnabled(guest.id, false);
    expect(toggled.guestNetwork!.enabled, isFalse);
  });

  test('reboot resets the reported uptime', () async {
    final before = await client.loadSnapshot();
    expect(before.status.uptime.inDays, greaterThanOrEqualTo(3));

    final after = await client.reboot();
    expect(after.status.uptime.inMinutes, lessThan(2));
  });
}
