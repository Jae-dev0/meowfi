import 'package:mercusys_manager/core/ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/refresh_action.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/topology_strip.dart';
import '../../domain/models/connected_device.dart';
import '../../domain/models/failure.dart';
import '../../domain/models/router_snapshot.dart';
import '../../domain/models/router_status.dart';
import '../../domain/models/session.dart';
import '../../domain/models/wifi_network.dart';
import '../../state/app_scope.dart';
import '../devices/device_status_dot.dart';
import '../network/network_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  /// Switches the bottom navigation tab (0 overview, 1 devices, 2 wifi,
  /// 3 settings).
  final ValueChanged<int> onNavigate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _guestBusy = false;

  Future<void> _toggleGuest(WifiNetwork guest) async {
    if (_guestBusy) return;
    final controller = AppScope.of(context);
    final target = !guest.enabled;

    if (!target) {
      final confirmed = await confirmAction(
        context,
        title: 'Turn off the guest network?',
        message:
            'Guest devices will lose their connection until you turn the '
            'guest network back on.',
        confirmLabel: 'Turn off',
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }

    setState(() => _guestBusy = true);
    try {
      await controller.setNetworkEnabled(guest, target);
      if (!mounted) return;
      showAppSnackBar(
        context,
        target ? 'Guest network turned on.' : 'Guest network turned off.',
      );
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, routerErrorMessage(error));
    } finally {
      if (mounted) setState(() => _guestBusy = false);
    }
  }

  void _openNetwork() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NetworkScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final snapshot = controller.snapshot;
    final session = controller.session;

    return PageScaffold(
      appBar: AppBar(
        title: const Text('Home network'),
        actions: [
          RefreshAction(
            refreshing: controller.refreshing,
            onRefresh: controller.refresh,
          ),
        ],
      ),
      body: snapshot == null || session == null
          ? ErrorState(
              title: 'Router details are not loaded',
              message: controller.loadError?.message ??
                  'Refresh to ask the router for its current status.',
              onRetry: controller.refresh,
            )
          : RefreshIndicator(
              onRefresh: controller.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  if (controller.loadError != null) ...[
                    _RefreshError(
                      failure: controller.loadError!,
                      onRetry: controller.refresh,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _InternetCard(
                    status: snapshot.status,
                    onlineDevices: snapshot.onlineCount,
                  ),
                  const SectionHeading(title: 'Controls'),
                  _ControlsCard(
                    guest: snapshot.guestNetwork,
                    guestBusy: _guestBusy,
                    onToggleGuest: _toggleGuest,
                    onOpenNetwork: _openNetwork,
                  ),
                  SectionHeading(
                    title: 'Wi-Fi',
                    trailing: TextButton(
                      onPressed: () => widget.onNavigate(2),
                      child: const Text('Manage'),
                    ),
                  ),
                  _WifiCard(
                    snapshot: snapshot,
                    onOpen: () => widget.onNavigate(2),
                  ),
                  SectionHeading(
                    title: 'Connected devices',
                    caption:
                        '${snapshot.onlineCount} online of ${snapshot.devices.length}',
                    trailing: TextButton(
                      onPressed: () => widget.onNavigate(1),
                      child: const Text('View all'),
                    ),
                  ),
                  _DevicesCard(
                    devices: snapshot.devices,
                    onOpen: () => widget.onNavigate(1),
                  ),
                  const SizedBox(height: 18),
                  _LastChecked(status: snapshot.status, session: session),
                ],
              ),
            ),
    );
  }
}

class _RefreshError extends StatelessWidget {
  const _RefreshError({required this.failure, required this.onRetry});

  final RouterFailure failure;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.sync_problem, size: 19, color: colors.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Could not refresh',
                  style: context.texts.labelLarge?.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  failure.message,
                  style: context.texts.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: colors.onErrorContainer,
            ),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class _InternetCard extends StatelessWidget {
  const _InternetCard({required this.status, required this.onlineDevices});

  final RouterStatus status;
  final int onlineDevices;

  @override
  Widget build(BuildContext context) {
    final online = status.internetOnline;
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      borderColor: online ? null : context.colors.error,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            online ? 'Internet is up' : 'Internet is offline',
            style: context.texts.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            online
                ? 'WAN ${status.wanIp}  ·  ${status.connectionType}'
                : 'No WAN connection. Check the cable at the router and the '
                    'Converge modem, then refresh.',
            style: context.texts.bodyMedium?.copyWith(
              color: online ? context.muted : context.colors.error,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          TopologyStrip(
            internetOnline: online,
            onlineDevices: onlineDevices,
          ),
          const SizedBox(height: 18),
          _MetricGrid(
            lanIp: status.lanIp,
            uptime: formatUptime(status.uptime),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.lanIp, required this.uptime});

  final String lanIp;
  final String uptime;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final columns = scale > 1.6 ? 1 : 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - (columns - 1) * 16) / columns;
        return Wrap(
          spacing: 16,
          runSpacing: 14,
          children: [
            SizedBox(
              width: width,
              child: _Metric(
                label: 'LAN address',
                value: lanIp,
                mono: true,
              ),
            ),
            SizedBox(
              width: width,
              child: _Metric(
                label: 'Uptime',
                value: uptime,
                mono: false,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.mono,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final base = context.texts.bodyLarge ?? const TextStyle();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.texts.bodySmall?.copyWith(color: context.muted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: mono
              ? context.mono(base, fontWeight: FontWeight.w600)
              : context.tabular(base, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _ControlsCard extends StatelessWidget {
  const _ControlsCard({
    required this.guest,
    required this.guestBusy,
    required this.onToggleGuest,
    required this.onOpenNetwork,
  });

  final WifiNetwork? guest;
  final bool guestBusy;
  final ValueChanged<WifiNetwork> onToggleGuest;
  final VoidCallback onOpenNetwork;

  @override
  Widget build(BuildContext context) {
    final enabled = guest?.enabled ?? false;
    final guestDetail = guest == null
        ? 'Not reported by this router'
        : '${guest!.ssid}  ·  ${enabled ? 'On' : 'Off'}';

    return SectionCard(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
            leading: Icon(
              Icons.group_outlined,
              size: 22,
              color: context.muted,
            ),
            title: Text('Guest Wi-Fi', style: context.texts.titleSmall),
            subtitle: Text(
              guestDetail,
              style: context.texts.bodySmall?.copyWith(color: context.muted),
            ),
            trailing: guestBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Semantics(
                    label: 'Guest Wi-Fi',
                    child: Switch.adaptive(
                      value: enabled,
                      onChanged: guest == null || guestBusy
                          ? null
                          : (_) => onToggleGuest(guest!),
                    ),
                  ),
            onTap: guest == null || guestBusy
                ? null
                : () => onToggleGuest(guest!),
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: context.hairline),
          ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
            leading: Icon(
              Icons.lan_outlined,
              size: 22,
              color: context.muted,
            ),
            title: Text('Network', style: context.texts.titleSmall),
            subtitle: Text(
              'WAN, LAN, DNS, and DHCP leases',
              style: context.texts.bodySmall?.copyWith(color: context.muted),
            ),
            trailing: Icon(
              Icons.chevron_right,
              size: 20,
              color: context.muted,
            ),
            onTap: onOpenNetwork,
          ),
        ],
      ),
    );
  }
}

class _WifiCard extends StatelessWidget {
  const _WifiCard({required this.snapshot, required this.onOpen});

  final RouterSnapshot snapshot;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final networks = <WifiNetwork>[
      if (snapshot.networkFor(WifiBand.twoPointFour) != null)
        snapshot.networkFor(WifiBand.twoPointFour)!,
      if (snapshot.networkFor(WifiBand.five) != null)
        snapshot.networkFor(WifiBand.five)!,
      if (snapshot.guestNetwork != null) snapshot.guestNetwork!,
    ];

    if (networks.isEmpty) {
      return SectionCard(
        padding: EdgeInsets.zero,
        child: EmptyState(
          icon: Icons.wifi_off_outlined,
          title: 'No Wi-Fi networks',
          message: 'The router did not report any wireless networks.',
          actionLabel: 'Open Wi-Fi',
          onAction: onOpen,
        ),
      );
    }

    return SectionCard(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        children: [
          for (var i = 0; i < networks.length; i++) ...[
            ListTile(
              onTap: onOpen,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              title: Text(networks[i].ssid, style: context.texts.titleSmall),
              subtitle: Text(
                '${networks[i].isGuest ? 'Guest' : networks[i].band.label} - '
                '${networks[i].security.shortLabel}',
                style: context.texts.bodySmall?.copyWith(
                  color: context.muted,
                ),
              ),
              trailing: Text(
                networks[i].enabled ? 'On' : 'Off',
                style: context.texts.labelMedium?.copyWith(
                  color: networks[i].enabled
                      ? context.colors.primary
                      : context.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (i < networks.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: context.hairline,
              ),
          ],
        ],
      ),
    );
  }
}

class _DevicesCard extends StatelessWidget {
  const _DevicesCard({required this.devices, required this.onOpen});

  final List<ConnectedDevice> devices;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) {
      return SectionCard(
        padding: EdgeInsets.zero,
        child: EmptyState(
          icon: Icons.devices_other_outlined,
          title: 'No devices reported',
          message: 'The router has not listed any connected clients.',
          actionLabel: 'Open devices',
          onAction: onOpen,
        ),
      );
    }

    final preview = [...devices]..sort((a, b) {
        if (a.online != b.online) return a.online ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    final shown = preview.take(3).toList(growable: false);

    return SectionCard(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            ListTile(
              onTap: onOpen,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              leading: DeviceStatusDot(
                online: shown[i].online,
                blocked: shown[i].blocked,
              ),
              title: Text(shown[i].name, style: context.texts.titleSmall),
              subtitle: Text(
                '${shown[i].ip} - ${shown[i].band.label}',
                style: context.texts.bodySmall?.copyWith(
                  color: context.muted,
                ),
              ),
              trailing: shown[i].blocked
                  ? const StatusPill(label: 'Blocked', tone: PillTone.negative)
                  : null,
            ),
            if (i < shown.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: context.hairline,
              ),
          ],
        ],
      ),
    );
  }
}

class _LastChecked extends StatelessWidget {
  const _LastChecked({required this.status, required this.session});

  final RouterStatus status;
  final Session session;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${status.model}  |  ${status.firmware}',
          style: context.texts.bodySmall?.copyWith(color: context.muted),
        ),
        const SizedBox(height: 2),
        Text(
          'Last checked ${formatClock(status.checkedAt)}  |  ${session.host}',
          style: context.texts.bodySmall?.copyWith(color: context.muted),
        ),
      ],
    );
  }
}
