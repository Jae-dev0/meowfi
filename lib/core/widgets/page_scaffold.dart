import 'package:mercusys_manager/core/ui.dart';

import '../../state/app_scope.dart';
import 'demo_banner.dart';

/// A screen scaffold that keeps the demo label visible on every page inside a
/// demo session. The label is deliberately persistent; the session ends from
/// Settings, where the discard is confirmed.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final showDemoBanner = controller.session?.isDemo ?? false;

    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: Column(
        children: [
          if (showDemoBanner) const DemoBanner(),
          Expanded(child: body),
        ],
      ),
    );
  }
}
