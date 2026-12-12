import 'package:mercusys_manager/core/ui.dart';

import '../theme/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: compact ? 38 : 44,
          height: compact ? 38 : 44,
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.router_outlined,
            size: compact ? 21 : 24,
            color: context.colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mercusys Manager',
                style: (compact
                        ? context.texts.titleMedium
                        : context.texts.titleLarge)
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 1),
              Text(
                'MR80X router control',
                style: context.texts.bodySmall?.copyWith(color: context.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
