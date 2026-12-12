import 'package:mercusys_manager/core/ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/router_address.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/status_pill.dart';
import '../../domain/models/failure.dart';
import '../../state/app_scope.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController(text: '192.168.1.1');

  bool _checking = false;
  bool _startingDemo = false;
  String? _error;
  String? _probeMessage;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _checkRouter() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _checking = true;
      _error = null;
      _probeMessage = null;
    });

    try {
      final result = await AppScope.of(context).checkRouter(_address.text);
      if (!mounted) return;
      setState(() => _probeMessage = result.message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = routerErrorMessage(error));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _startDemo() async {
    if (_startingDemo) return;
    setState(() {
      _startingDemo = true;
      _error = null;
      _probeMessage = null;
    });

    try {
      await AppScope.of(context).startDemo();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = routerErrorMessage(error));
    } finally {
      if (mounted) setState(() => _startingDemo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final overlay = isDark
        ? SystemUiOverlayStyle.light
            .copyWith(statusBarColor: Colors.transparent)
        : SystemUiOverlayStyle.dark
            .copyWith(statusBarColor: Colors.transparent);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 60,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const BrandMark(),
                          const SizedBox(height: 32),
                          Text(
                            'The router, without the browser tab.',
                            style: context.texts.headlineSmall,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Check the MR80X on your home network, or look '
                            'around the interface with sample data.',
                            style: context.texts.bodyLarge?.copyWith(
                              color: context.muted,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 28),
                          _buildConnectCard(context),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed:
                                _startingDemo || _checking ? null : _startDemo,
                            icon: _startingDemo
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.visibility_outlined),
                            label: Text(
                              _startingDemo
                                  ? 'Opening demo...'
                                  : 'Explore with demo data',
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Demo data stays on this device. The connection '
                            'check only requests the router home page; it does '
                            'not send a password or change a setting.',
                            style: context.texts.bodySmall?.copyWith(
                              color: context.muted,
                              height: 1.45,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Version 0.1.0  |  Target: Mercusys MR80X',
                            style: context.texts.bodySmall?.copyWith(
                              color: context.muted,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildConnectCard(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Router address',
              style: context.texts.titleSmall,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _address,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              onFieldSubmitted: (_) => _checkRouter(),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              decoration: const InputDecoration(
                hintText: '192.168.1.1',
                prefixText: '',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter the router address.';
                }
                try {
                  parseRouterAddress(value);
                  return null;
                } on RouterFailure catch (failure) {
                  return failure.message;
                }
              },
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _checking ? null : _checkRouter,
              child: _checking
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text('Checking...'),
                      ],
                    )
                  : const Text('Check connection'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              _MessageBox(
                tone: PillTone.negative,
                icon: Icons.error_outline,
                title: 'Connection check failed',
                message: _error!,
              ),
            ],
            if (_probeMessage != null) ...[
              const SizedBox(height: 14),
              _MessageBox(
                tone: PillTone.positive,
                icon: Icons.check_circle_outline,
                title: 'Router answered',
                message: _probeMessage!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({
    required this.tone,
    required this.icon,
    required this.title,
    required this.message,
  });

  final PillTone tone;
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (tone) {
      PillTone.negative => (colors.errorContainer, colors.onErrorContainer),
      PillTone.positive => (colors.primaryContainer, colors.onPrimaryContainer),
      _ => (colors.secondaryContainer, colors.onSecondaryContainer),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.texts.labelLarge?.copyWith(color: foreground),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: context.texts.bodySmall?.copyWith(
                    color: foreground,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
