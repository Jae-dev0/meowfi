import 'package:mercusys_manager/core/ui.dart';

import 'core/theme/app_theme.dart';
import 'features/connect/connect_screen.dart';
import 'features/shell/app_shell.dart';
import 'state/app_controller.dart';
import 'state/app_scope.dart';

class MercusysManagerApp extends StatefulWidget {
  const MercusysManagerApp({super.key});

  @override
  State<MercusysManagerApp> createState() => _MercusysManagerAppState();
}

class _MercusysManagerAppState extends State<MercusysManagerApp> {
  final AppController _controller = AppController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            key: ValueKey(_controller.hasSession),
            title: 'Mercusys Manager',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _controller.themeMode,
            home: _controller.hasSession
                ? const AppShell()
                : const ConnectScreen(),
          );
        },
      ),
    );
  }
}
