import 'package:mercusys_manager/core/ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/section_heading.dart';

class RemoteAccessScreen extends StatelessWidget {
  const RemoteAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      appBar: AppBar(title: const Text('Remote access')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          SectionCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Not configured', style: context.texts.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Remote access is off. A safe connection from outside the '
                  'home needs a verified route and a secure tunnel. This '
                  'version does not set one up.',
                  style: context.texts.bodyMedium?.copyWith(
                    color: context.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.errorContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.gpp_maybe_outlined,
                  size: 20,
                  color: context.colors.onErrorContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Do not expose the admin page',
                        style: context.texts.titleSmall?.copyWith(
                          color: context.colors.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Port forwarding the router web interface to the '
                        'internet puts the admin login on a public address. '
                        'Use a VPN or a tunnel instead.',
                        style: context.texts.bodySmall?.copyWith(
                          color: context.colors.onErrorContainer,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeading(title: 'A route back to the router'),
          SectionCard(
            child: Text(
              'Converge may put the router behind carrier-grade NAT. An '
              'inbound VPN then will not connect, even with the right router '
              'settings. A router VPN server or an outbound tunnel kept open '
              'by the router or a small device is the safe path.',
              style: context.texts.bodyMedium?.copyWith(
                color: context.muted,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
