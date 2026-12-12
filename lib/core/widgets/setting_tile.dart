import 'package:mercusys_manager/core/ui.dart';

import '../theme/app_theme.dart';

class SettingTile extends StatelessWidget {
  const SettingTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final iconSize = 21 * (scale > 1.45 ? 1.45 : scale);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      minVerticalPadding: 10,
      leading: icon == null
          ? null
          : Icon(
              icon,
              size: iconSize,
              color: destructive ? context.colors.error : context.muted,
            ),
      title: Text(
        title,
        style: context.texts.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
          color: destructive ? context.colors.error : null,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: context.texts.bodySmall?.copyWith(
                color: context.muted,
                height: 1.35,
              ),
            ),
      trailing: trailing ??
          (onTap == null || destructive
              ? null
              : Icon(Icons.chevron_right, size: 20, color: context.muted)),
    );
  }
}
