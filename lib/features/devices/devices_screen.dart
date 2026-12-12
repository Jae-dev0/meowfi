import 'package:mercusys_manager/core/ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/refresh_action.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/status_pill.dart';
import '../../domain/models/connected_device.dart';
import '../../domain/models/failure.dart';
import '../../domain/models/router_snapshot.dart';
import '../../domain/models/wifi_network.dart';
import '../../state/app_controller.dart';
import '../../state/app_scope.dart';
import 'device_status_dot.dart';

enum _DeviceFilter { all, online, blocked }

enum _DeviceMenuAction { details, copyIp, copyMac, toggleBlock }

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final _search = TextEditingController();
  _DeviceFilter _filter = _DeviceFilter.all;
  String? _busyMac;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _filter = _DeviceFilter.all);
  }

  Future<void> _setBlocked(
    ConnectedDevice device,
    bool block, {
    bool confirmFirst = true,
  }) async {
    if (_busyMac != null) return;

    if (block && confirmFirst) {
      final confirmed = await confirmAction(
        context,
        title: 'Block ${device.name}?',
        message:
            'It will lose access to the home network until you unblock it. '
            'This uses the router access control list.',
        confirmLabel: 'Block device',
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }

    final controller = AppScope.of(context);
    setState(() => _busyMac = device.mac);
    try {
      await controller.setDeviceBlocked(device, block);
      if (!mounted) return;
      showAppSnackBar(
        context,
        block ? '${device.name} blocked.' : '${device.name} unblocked.',
        actionLabel: block ? 'Undo' : null,
        onAction: block
            ? () {
                if (mounted) {
                  _setBlocked(device, false, confirmFirst: false);
                }
              }
            : null,
      );
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, routerErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busyMac = null);
    }
  }

  void _copy(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    showAppSnackBar(context, '$label copied.');
  }

  Future<void> _showDetails(ConnectedDevice device) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _DeviceDetailsSheet(
          device: device,
          onToggleBlock: () {
            Navigator.of(sheetContext).pop();
            _setBlocked(device, !device.blocked);
          },
        );
      },
    );
  }

  bool _matches(ConnectedDevice device) {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return true;
    return device.name.toLowerCase().contains(query) ||
        device.ip.toLowerCase().contains(query) ||
        device.mac.toLowerCase().contains(query);
  }

  List<_DeviceGroup> _groups(RouterSnapshot snapshot) {
    final matching = snapshot.devices.where(_matches).toList();
    final all = <_DeviceGroup>[];

    List<_DeviceGroup> forFilter(_DeviceFilter filter) {
      switch (filter) {
        case _DeviceFilter.online:
          return [
            _DeviceGroup(
              'Online',
              matching.where((d) => d.online && !d.blocked).toList(),
            ),
          ];
        case _DeviceFilter.blocked:
          return [
            _DeviceGroup(
              'Blocked',
              matching.where((d) => d.blocked).toList(),
            ),
          ];
        case _DeviceFilter.all:
          return [
            _DeviceGroup(
              'Online',
              matching.where((d) => d.online && !d.blocked).toList(),
            ),
            _DeviceGroup(
              'Blocked',
              matching.where((d) => d.blocked).toList(),
            ),
            _DeviceGroup(
              'Offline',
              matching.where((d) => !d.online && !d.blocked).toList(),
            ),
          ];
      }
    }

    for (final group in forFilter(_filter)) {
      group.devices.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      if (group.devices.isNotEmpty) all.add(group);
    }
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final snapshot = controller.snapshot;

    return PageScaffold(
      appBar: AppBar(
        title: const Text('Devices'),
        actions: [
          RefreshAction(
            refreshing: controller.refreshing,
            onRefresh: controller.refresh,
          ),
        ],
      ),
      body: snapshot == null
          ? ErrorState(
              title: 'Devices are not loaded',
              message: controller.loadError?.message ??
                  'Refresh to ask the router for its client list.',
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
    final groups = _groups(snapshot);
    final hasFilters = _search.text.trim().isNotEmpty ||
        _filter != _DeviceFilter.all;

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => FocusScope.of(context).unfocus(),
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: InputDecoration(
              hintText: 'Search devices',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterChip(
                label: 'All ${snapshot.devices.length}',
                selected: _filter == _DeviceFilter.all,
                onSelected: () =>
                    setState(() => _filter = _DeviceFilter.all),
              ),
              _FilterChip(
                label: 'Online ${snapshot.onlineCount}',
                selected: _filter == _DeviceFilter.online,
                onSelected: () =>
                    setState(() => _filter = _DeviceFilter.online),
              ),
              _FilterChip(
                label: 'Blocked ${snapshot.blockedDevices.length}',
                selected: _filter == _DeviceFilter.blocked,
                onSelected: () =>
                    setState(() => _filter = _DeviceFilter.blocked),
              ),
            ],
          ),
          if (groups.isEmpty) ...[
            const SizedBox(height: 14),
            SectionCard(
              padding: EdgeInsets.zero,
              child: EmptyState(
                icon: Icons.filter_alt_off_outlined,
                title: 'No devices match',
                message: hasFilters
                    ? 'Nothing in the current filter matches that search.'
                    : 'The router has not reported any connected devices.',
                actionLabel: hasFilters ? 'Clear filters' : null,
                onAction: hasFilters ? _clearFilters : null,
              ),
            ),
          ] else
            for (final group in groups) ...[
              _GroupHeading(title: group.title, count: group.devices.length),
              SectionCard(
                padding: EdgeInsets.zero,
                clip: true,
                child: Column(
                  children: [
                    for (var i = 0; i < group.devices.length; i++) ...[
                      _DeviceRow(
                        device: group.devices[i],
                        busy: _busyMac == group.devices[i].mac,
                        onOpen: () => _showDetails(group.devices[i]),
                        onAction: (action) =>
                            _handleAction(action, group.devices[i]),
                      ),
                      if (i < group.devices.length - 1)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: context.hairline,
                        ),
                    ],
                  ],
                ),
              ),
            ],
          if (groups.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Blocked devices stay in the list until you unblock them. '
              'Access control depends on firmware support.',
              style: context.texts.bodySmall?.copyWith(
                color: context.muted,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _handleAction(_DeviceMenuAction action, ConnectedDevice device) {
    switch (action) {
      case _DeviceMenuAction.details:
        _showDetails(device);
      case _DeviceMenuAction.copyIp:
        _copy(device.ip, 'IP address');
      case _DeviceMenuAction.copyMac:
        _copy(device.mac, 'MAC address');
      case _DeviceMenuAction.toggleBlock:
        _setBlocked(device, !device.blocked);
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      selectedColor: context.colors.primaryContainer,
      side: BorderSide(color: context.hairline),
      labelStyle: context.texts.labelMedium?.copyWith(
        color: selected
            ? context.colors.onPrimaryContainer
            : context.muted,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _GroupHeading extends StatelessWidget {
  const _GroupHeading({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Text(title, style: context.texts.titleSmall),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: context.texts.bodySmall?.copyWith(color: context.muted),
          ),
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.device,
    required this.busy,
    required this.onOpen,
    required this.onAction,
  });

  final ConnectedDevice device;
  final bool busy;
  final VoidCallback onOpen;
  final ValueChanged<_DeviceMenuAction> onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      onTap: onOpen,
      titleAlignment: ListTileTitleAlignment.top,
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      leading: SizedBox(
        width: 16,
        height: 24,
        child: Center(
          child: DeviceStatusDot(
            online: device.online,
            blocked: device.blocked,
          ),
        ),
      ),
      title: Text(device.name, style: context.texts.titleSmall),
      subtitle: Text(
        '${device.ip}  |  ${device.band.label}',
        style: context.texts.bodySmall?.copyWith(color: context.muted),
      ),
      trailing: busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : PopupMenuButton<_DeviceMenuAction>(
              tooltip: 'Actions for ${device.name}',
              onSelected: onAction,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: _DeviceMenuAction.details,
                  child: Text('Details'),
                ),
                const PopupMenuItem(
                  value: _DeviceMenuAction.copyIp,
                  child: Text('Copy IP address'),
                ),
                const PopupMenuItem(
                  value: _DeviceMenuAction.copyMac,
                  child: Text('Copy MAC address'),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: _DeviceMenuAction.toggleBlock,
                  child: Text(
                    device.blocked ? 'Unblock device' : 'Block device',
                    style: TextStyle(
                      color: device.blocked ? colors.primary : colors.error,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DeviceDetailsSheet extends StatelessWidget {
  const _DeviceDetailsSheet({
    required this.device,
    required this.onToggleBlock,
  });

  final ConnectedDevice device;
  final VoidCallback onToggleBlock;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = device.blocked
        ? 'Blocked'
        : device.online
            ? 'Online'
            : 'Offline';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(device.name, style: context.texts.titleLarge),
                ),
                StatusPill(
                  label: status,
                  tone: device.blocked
                      ? PillTone.negative
                      : device.online
                          ? PillTone.positive
                          : PillTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SectionCard(
              padding: EdgeInsets.zero,
              clip: true,
              child: Column(
                children: [
                  InfoRow(label: 'IP address', value: device.ip, mono: true),
                  InfoRow(label: 'MAC address', value: device.mac, mono: true),
                  InfoRow(label: 'Band', value: device.band.label),
                  InfoRow(
                    label: 'Last seen',
                    value: device.online
                        ? 'Now'
                        : formatRelative(device.lastSeen, DateTime.now()),
                  ),
                  InfoRow(
                    label: 'Access',
                    value: device.blocked
                        ? 'Blocked by access control'
                        : 'Allowed',
                    showDivider: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: onToggleBlock,
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    device.blocked ? colors.primary : colors.error,
                side: BorderSide(
                  color: device.blocked ? colors.primary : colors.error,
                ),
              ),
              icon: Icon(
                device.blocked ? Icons.lock_open_outlined : Icons.block_outlined,
              ),
              label: Text(
                device.blocked ? 'Unblock device' : 'Block device',
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceGroup {
  _DeviceGroup(this.title, this.devices);

  final String title;
  final List<ConnectedDevice> devices;
}
