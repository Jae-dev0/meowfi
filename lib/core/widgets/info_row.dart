import 'package:mercusys_manager/core/ui.dart';

import '../theme/app_theme.dart';

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.mono = false,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool mono;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final valueStyle = mono
        ? context.mono(
            context.texts.bodyMedium ?? const TextStyle(),
            fontWeight: FontWeight.w500,
          )
        : context.texts.bodyMedium?.copyWith(fontWeight: FontWeight.w500);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: context.texts.bodyMedium?.copyWith(
                    color: context.muted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 5,
                child: mono
                    ? SelectableText(
                        value,
                        textAlign: TextAlign.end,
                        style: valueStyle,
                      )
                    : Text(
                        value,
                        textAlign: TextAlign.end,
                        style: valueStyle,
                      ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, indent: 16, endIndent: 16, color: context.hairline),
      ],
    );
  }
}
