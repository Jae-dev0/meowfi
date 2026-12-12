import 'package:mercusys_manager/core/ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/setting_tile.dart';
import '../../domain/models/failure.dart';
import '../../state/app_scope.dart';
import '../network/network_screen.dart';
import 'remote_access_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _exitSession(BuildContext context) async {
    final controller = AppScope.of(context);
    final isDemo = controller.session?.isDemo ?? false;
    if (isDemo) {
      final confirmed = await confirmAction(
        context,
        title: 'Exit the demo?',
        message:
            'Demo changes are kept in memory and are discarded. The sample '
            'router is rebuilt the next time you open the demo.',
        confirmLabel: 'Exit demo',
      );
      if (!confirmed || !context.mounted) return;
    }
    await controller.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final session = controller.session;

    return PageScaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const SectionHeading(title: 'Session'),
          SectionCard(
            padding: EdgeInsets.zero,
            clip: true,
            child: Column(
              children: [
                SettingTile(
                  icon: session?.isDemo ?? true
                      ? Icons.science_outlined
                      : Icons.router_outlined,
                  title: session?.isDemo ?? true
                      ? 'Demo session'
                      : 'Router session',
                  subtitle: session == null
                      ? 'No session'
                      : session.isDemo
                          ? 'Sample data stored in memory on this device'
                          : session.host,
                ),
                Divider(height: 1, color: context.hairline),
                SettingTile(
                  icon: Icons.logout,
                  title: session?.isDemo ?? true
                      ? 'Exit demo'
                      : 'Disconnect',
                  subtitle: session?.isDemo ?? true
                      ? 'Discard demo changes'
                      : 'End this session on the phone',
                  onTap: () => _exitSession(context),
                  destructive: true,
                ),
              ],
            ),
          ),
          const SectionHeading(
            title: 'Appearance',
            caption: 'The app follows the system theme by default.',
          ),
          SectionCard(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ThemeChip(
                  label: 'System',
                  selected: controller.themeMode == ThemeMode.system,
                  onSelected: () =>
                      controller.setThemeMode(ThemeMode.system),
                ),
                _ThemeChip(
                  label: 'Light',
                  selected: controller.themeMode == ThemeMode.light,
                  onSelected: () =>
                      controller.setThemeMode(ThemeMode.light),
                ),
                _ThemeChip(
                  label: 'Dark',
                  selected: controller.themeMode == ThemeMode.dark,
                  onSelected: () => controller.setThemeMode(ThemeMode.dark),
                ),
              ],
            ),
          ),
          const SectionHeading(title: 'Router and network'),
          SectionCard(
            padding: EdgeInsets.zero,
            clip: true,
            child: Column(
              children: [
                SettingTile(
                  icon: Icons.settings_ethernet,
                  title: 'Network details',
                  subtitle: 'WAN, LAN, DNS, and DHCP leases',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NetworkScreen(),
                    ),
                  ),
                ),
                Divider(height: 1, color: context.hairline),
                SettingTile(
                  icon: Icons.vpn_lock_outlined,
                  title: 'Remote access',
                  subtitle: 'Off. See what a safe setup needs.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RemoteAccessScreen(),
                    ),
                  ),
                ),
                Divider(height: 1, color: context.hairline),
                const _RebootTile(),
              ],
            ),
          ),
          const SectionHeading(title: 'Not in this build'),
          SectionCard(
            child: Text(
              'Parental controls, QoS and traffic analytics, configuration '
              'backup, and real router sign-in are still open in the plan. '
              'They need firmware APIs verified on the MR80X.',
              style: context.texts.bodyMedium?.copyWith(
                color: context.muted,
                height: 1.45,
              ),
            ),
          ),
          const SectionHeading(title: 'About'),
          SectionCard(
            padding: EdgeInsets.zero,
            clip: true,
            child: Column(
              children: [
                const InfoRow(label: 'App version', value: '0.1.0'),
                const InfoRow(label: 'Target router', value: 'Mercusys MR80X'),
                const InfoRow(label: 'Platform', value: 'Flutter / Android'),
                const InfoRow(
                  label: 'Credentials',
                  value: 'Not stored in this build',
                ),
                const InfoRow(
                  label: 'Package',
                  value: 'com.jae.mercusysmanager',
                  mono: true,
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Built from the Mercusys Manager development plan. Demo values '
            'are sample data and are not read from a router.',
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

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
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

/// Reboot is destructive and rare, so it lives with the router tools instead
/// of sitting beside the everyday controls on the home screen.
class _RebootTile extends StatefulWidget {
  const _RebootTile();

  @override
  State<_RebootTile> createState() => _RebootTileState();
}

class _RebootTileState extends State<_RebootTile> {
  bool _busy = false;

  Future<void> _reboot() async {
    final controller = AppScope.of(context);
    final isDemo = controller.session?.isDemo ?? false;
    final confirmed = await confirmAction(
      context,
      title: 'Reboot the router?',
      message:
          'The network goes offline for about a minute. Everyone connected '
          'will be disconnected.',
      confirmLabel: 'Reboot',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      await controller.reboot();
      if (!mounted) return;
      showAppSnackBar(
        context,
        isDemo
            ? 'Demo reboot simulated. Uptime was reset.'
            : 'Reboot requested. The router should be back in about a minute.',
      );
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, routerErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingTile(
      icon: Icons.restart_alt,
      title: 'Reboot router',
      subtitle: _busy
          ? 'Restarting the router...'
          : 'Network drops for about a minute.',
      onTap: _busy ? null : _reboot,
      destructive: true,
      trailing: _busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
    );
  }
}
