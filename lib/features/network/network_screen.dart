import 'package:mercusys_manager/core/ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/refresh_action.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/states.dart';
import '../../domain/models/router_snapshot.dart';
import '../../state/app_scope.dart';

class NetworkScreen extends StatelessWidget {
  const NetworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final snapshot = controller.snapshot;

    return PageScaffold(
      appBar: AppBar(
        title: const Text('Network'),
        actions: [
          RefreshAction(
            refreshing: controller.refreshing,
            onRefresh: controller.refresh,
          ),
        ],
      ),
      body: snapshot == null
          ? ErrorState(
              title: 'Network details are not loaded',
              message: controller.loadError?.message ??
                  'Refresh to ask the router for its current network details.',
              onRetry: controller.refresh,
            )
          : RefreshIndicator(
              onRefresh: controller.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  const SectionHeading(
                    title: 'Internet (WAN)',
                    caption: 'This screen is view only.',
                  ),
                  SectionCard(
                    padding: EdgeInsets.zero,
                    clip: true,
                    child: Column(
                      children: [
                        InfoRow(
                          label: 'Status',
                          value: snapshot.status.internetOnline
                              ? 'Connected'
                              : 'Offline',
                        ),
                        InfoRow(
                          label: 'WAN address',
                          value: snapshot.status.wanIp,
                          mono: true,
                        ),
                        InfoRow(
                          label: 'Gateway',
                          value: snapshot.status.gateway,
                          mono: true,
                        ),
                        InfoRow(
                          label: 'Connection',
                          value: snapshot.status.connectionType,
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),
                  const SectionHeading(title: 'Home network (LAN)'),
                  SectionCard(
                    padding: EdgeInsets.zero,
                    clip: true,
                    child: Column(
                      children: [
                        InfoRow(
                          label: 'Router address',
                          value: snapshot.status.lanIp,
                          mono: true,
                        ),
                        InfoRow(
                          label: 'Subnet mask',
                          value: snapshot.status.lanSubnet,
                          mono: true,
                        ),
                        InfoRow(
                          label: 'DNS servers',
                          value: snapshot.status.dnsServers.join('\n'),
                          mono: true,
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),
                  SectionHeading(
                    title: 'DHCP leases',
                    caption:
                        'Clients that received an address from the router.',
                  ),
                  SectionCard(
                    padding: EdgeInsets.zero,
                    clip: true,
                    child: snapshot.leases.isEmpty
                        ? const EmptyState(
                            icon: Icons.assignment_outlined,
                            title: 'No active leases',
                            message:
                                'The router has not reported any DHCP leases.',
                          )
                        : _LeaseList(snapshot: snapshot),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Address changes and static reservations are not available '
                    'yet. They need router commands verified against this '
                    'firmware.',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.muted,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LeaseList extends StatelessWidget {
  const _LeaseList({required this.snapshot});

  final RouterSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Column(
      children: [
        for (var i = 0; i < snapshot.leases.length; i++) ...[
          _LeaseRow(
            hostname: snapshot.leases[i].hostname,
            ip: snapshot.leases[i].ip,
            mac: snapshot.leases[i].mac,
            expiry: formatLeaseExpiry(snapshot.leases[i].expiresAt, now),
          ),
          if (i < snapshot.leases.length - 1)
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: context.hairline,
            ),
        ],
      ],
    );
  }
}

class _LeaseRow extends StatelessWidget {
  const _LeaseRow({
    required this.hostname,
    required this.ip,
    required this.mac,
    required this.expiry,
  });

  final String hostname;
  final String ip;
  final String mac;
  final String expiry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  hostname,
                  style: context.texts.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                expiry,
                style: context.texts.bodySmall?.copyWith(color: context.muted),
              ),
            ],
          ),
          const SizedBox(height: 3),
          SelectableText(
            ip,
            style: context.mono(context.texts.bodyMedium ?? const TextStyle()),
          ),
          const SizedBox(height: 1),
          SelectableText(
            mac,
            style: context.mono(
              context.texts.bodySmall ?? const TextStyle(),
              color: context.muted,
            ),
          ),
        ],
      ),
    );
  }
}
