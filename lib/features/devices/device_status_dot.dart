import 'package:mercusys_manager/core/ui.dart';

import '../../core/theme/app_theme.dart';

class DeviceStatusDot extends StatelessWidget {
  const DeviceStatusDot({
    super.key,
    required this.online,
    required this.blocked,
    this.size = 9,
  });

  final bool online;
  final bool blocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = blocked
        ? colors.error
        : online
            ? colors.primary
            : colors.outline;
    final label = blocked ? 'Blocked' : online ? 'Online' : 'Offline';

    return Semantics(
      label: label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
