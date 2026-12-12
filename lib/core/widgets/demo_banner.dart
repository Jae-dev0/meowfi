import 'package:mercusys_manager/core/ui.dart';

import '../theme/app_theme.dart';

/// A persistent, non-dismissible reminder that the session is sample data.
///
/// Leaving the demo is a deliberate action in Settings, where it is confirmed,
/// rather than a stray tap on the chrome of every screen.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final iconSize = 16 * (scale > 1.5 ? 1.5 : scale);

    return Material(
      color: context.colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.science_outlined,
                size: iconSize,
                color: context.colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Demo data. Nothing is sent to a router.',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onPrimaryContainer,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
