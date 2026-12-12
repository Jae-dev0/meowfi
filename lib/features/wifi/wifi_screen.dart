import 'package:mercusys_manager/core/ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/refresh_action.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/states.dart';
import '../../domain/models/failure.dart';
import '../../domain/models/router_snapshot.dart';
import '../../domain/models/wifi_network.dart';
import '../../state/app_controller.dart';
import '../../state/app_scope.dart';
import 'wifi_edit_sheet.dart';

class WifiScreen extends StatefulWidget {
  const WifiScreen({super.key});

  @override
  State<WifiScreen> createState() => _WifiScreenState();
}

class _WifiScreenState extends State<WifiScreen> {
  final Set<String> _revealed = {};
  String? _busyId;

  Future<void> _setEnabled(WifiNetwork network, bool enabled) async {
    if (_busyId != null) return;

    if (!enabled) {
      final name =
          network.isGuest ? 'the guest network' : '${network.band.label} Wi-Fi';
      final confirmed = await confirmAction(
        context,
        title: 'Turn off $name?',
        message: network.isGuest
            ? 'Guest devices will lose their connection until you turn the '
                'guest network back on.'
            : 'Every device on ${network.band.label} will disconnect until you '
                'turn it back on.',
        confirmLabel: 'Turn off',
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }

    final controller = AppScope.of(context);
    setState(() => _busyId = network.id);
    try {
      await controller.setNetworkEnabled(network, enabled);
      if (!mounted) return;
      final name =
          network.isGuest ? 'Guest network' : '${network.band.label} Wi-Fi';
      showAppSnackBar(
        context,
        enabled ? '$name turned on.' : '$name turned off.',
      );
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, routerErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _edit(WifiNetwork network) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => WifiEditSheet(network: network),
    );
    if (saved == true && mounted) {
      showAppSnackBar(context, 'Wi-Fi settings saved.');
    }
  }

  void _toggleReveal(WifiNetwork network) {
    setState(() {
      if (!_revealed.add(network.id)) {
        _revealed.remove(network.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final snapshot = controller.snapshot;

    return PageScaffold(
      appBar: AppBar(
        title: const Text('Wi-Fi'),
        actions: [
          RefreshAction(
            refreshing: controller.refreshing,
            onRefresh: controller.refresh,
          ),
        ],
      ),
      body: snapshot == null
          ? ErrorState(
              title: 'Wi-Fi settings are not loaded',
              message: controller.loadError?.message ??
                  'Refresh to ask the router for its wireless settings.',
              onRetry: controller.refresh,
            )
          : _buildBody(context, controller, snapshot),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppController controller,
    RouterSnapshot snapshot,
  ) {
    final mainNetworks = [
      if (snapshot.networkFor(WifiBand.twoPointFour) != null)
        snapshot.networkFor(WifiBand.twoPointFour)!,
      if (snapshot.networkFor(WifiBand.five) != null)
        snapshot.networkFor(WifiBand.five)!,
    ];
    final guest = snapshot.guestNetwork;

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(
            'SSID, password, and security changes apply immediately. Devices '
            'on a band reconnect after a change.',
            style: context.texts.bodySmall?.copyWith(
              color: context.muted,
              height: 1.45,
            ),
          ),
          const SectionHeading(title: 'Main networks'),
          if (mainNetworks.isEmpty)
            SectionCard(
              padding: EdgeInsets.zero,
              child: EmptyState(
                icon: Icons.wifi_off_outlined,
                title: 'No main networks',
                message: 'The router did not report 2.4 GHz or 5 GHz settings.',
                actionLabel: 'Refresh',
                onAction: controller.refresh,
              ),
            )
          else
            for (var i = 0; i < mainNetworks.length; i++) ...[
              _WifiNetworkCard(
                network: mainNetworks[i],
                revealed: _revealed.contains(mainNetworks[i].id),
                busy: _busyId == mainNetworks[i].id,
                onReveal: () => _toggleReveal(mainNetworks[i]),
                onEnabled: (value) => _setEnabled(mainNetworks[i], value),
                onEdit: () => _edit(mainNetworks[i]),
              ),
              if (i < mainNetworks.length - 1) const SizedBox(height: 12),
            ],
          const SectionHeading(
            title: 'Guest network',
            caption: 'A separate network for visitors.',
          ),
          if (guest == null)
            SectionCard(
              padding: EdgeInsets.zero,
              child: EmptyState(
                icon: Icons.group_outlined,
                title: 'Guest network not reported',
                message: 'This firmware may not expose a guest network.',
              ),
            )
          else
            _WifiNetworkCard(
              network: guest,
              revealed: _revealed.contains(guest.id),
              busy: _busyId == guest.id,
              onReveal: () => _toggleReveal(guest),
              onEnabled: (value) => _setEnabled(guest, value),
              onEdit: () => _edit(guest),
            ),
          const SizedBox(height: 20),
          Text(
            'This build writes to the demo router. Real writes wait on the '
            'MR80X firmware API, as planned in phases 1 and 4.',
            style: context.texts.bodySmall?.copyWith(
              color: context.muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _WifiNetworkCard extends StatelessWidget {
  const _WifiNetworkCard({
    required this.network,
    required this.revealed,
    required this.busy,
    required this.onReveal,
    required this.onEnabled,
    required this.onEdit,
  });

  final WifiNetwork network;
  final bool revealed;
  final bool busy;
  final VoidCallback onReveal;
  final ValueChanged<bool> onEnabled;
  final VoidCallback onEdit;

  String get _maskedPassword {
    if (network.password.isEmpty) return 'Not set';
    final length = network.password.length;
    final count = length < 8 ? 8 : (length > 12 ? 12 : length);
    return List.filled(count, '•').join();
  }

  @override
  Widget build(BuildContext context) {
    final passwordStyle = context.mono(
      context.texts.bodyMedium ?? const TextStyle(),
    );

    return SectionCard(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                network.isGuest
                                    ? 'Guest network'
                                    : network.band.label,
                                style: context.texts.labelMedium?.copyWith(
                                  color: context.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            network.ssid,
                            style: context.texts.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${network.security.label}'
                            '${network.enabled ? '' : '  |  Off'}',
                            style: context.texts.bodySmall?.copyWith(
                              color: context.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    busy
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : Semantics(
                            label: network.enabled
                                ? 'Turn off ${network.ssid}'
                                : 'Turn on ${network.ssid}',
                            child: Switch.adaptive(
                              value: network.enabled,
                              onChanged: onEnabled,
                            ),
                          ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      'Password',
                      style: context.texts.bodySmall?.copyWith(
                        color: context.muted,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: revealed
                          ? SelectableText(
                              network.password.isEmpty
                                  ? 'Not set'
                                  : network.password,
                              style: passwordStyle,
                            )
                          : Text(
                              _maskedPassword,
                              style: passwordStyle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                    IconButton(
                      tooltip: revealed
                          ? 'Hide ${network.ssid} password'
                          : 'Show ${network.ssid} password',
                      onPressed: network.password.isEmpty ? null : onReveal,
                      icon: Icon(
                        revealed
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: context.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: context.hairline),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(
                  alignment: Alignment.centerLeft,
                ),
                onPressed: onEdit,
                child: Row(
                  children: [
                    const Icon(Icons.edit_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        network.isGuest
                            ? 'Edit guest network'
                            : 'Edit ${network.band.label}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
