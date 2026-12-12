import 'package:mercusys_manager/core/ui.dart';

import '../theme/app_theme.dart';

/// The signature element: the home network path, not a generic stat card.
class TopologyStrip extends StatelessWidget {
  const TopologyStrip({
    super.key,
    required this.internetOnline,
    required this.onlineDevices,
  });

  final bool internetOnline;
  final int onlineDevices;

  @override
  Widget build(BuildContext context) {
    final deviceLabel =
        onlineDevices == 1 ? '1 device' : '$onlineDevices devices';

    return Semantics(
      label:
          'Network path. Internet ${internetOnline ? 'connected' : 'offline'}. '
          'Router online. $deviceLabel online.',
      child: ExcludeSemantics(
        child: Row(
          children: [
            Expanded(
              child: _Node(
                icon: Icons.public,
                label: 'Internet',
                active: internetOnline,
              ),
            ),
            _Link(active: internetOnline),
            const Expanded(
              child: _Node(
                icon: Icons.router_outlined,
                label: 'MR80X',
                active: true,
              ),
            ),
            _Link(active: onlineDevices > 0),
            Expanded(
              child: _Node(
                icon: Icons.devices_other,
                label: deviceLabel,
                active: onlineDevices > 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.icon,
    required this.label,
    required this.active,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: active ? colors.primaryContainer : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? colors.primary : colors.outlineVariant,
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: active ? colors.onPrimaryContainer : context.muted,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.texts.bodySmall?.copyWith(
            color: active ? colors.onSurface : context.muted,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      child: Center(
        child: Container(
          height: 2,
          decoration: BoxDecoration(
            color: active
                ? context.colors.primary
                : context.colors.outlineVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}
