import 'package:mercusys_manager/core/ui.dart';

import '../theme/app_theme.dart';

enum PillTone { positive, negative, neutral, accent }

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = PillTone.neutral,
  });

  final String label;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (tone) {
      PillTone.positive => (colors.primaryContainer, colors.onPrimaryContainer),
      PillTone.negative => (colors.errorContainer, colors.onErrorContainer),
      PillTone.accent => (colors.secondaryContainer, colors.onSecondaryContainer),
      PillTone.neutral => (
          context.isDark ? const Color(0xFF1B2A24) : const Color(0xFFEDE9DE),
          context.muted,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.texts.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
