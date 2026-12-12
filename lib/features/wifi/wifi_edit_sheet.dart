import 'package:mercusys_manager/core/ui.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/failure.dart';
import '../../domain/models/wifi_network.dart';
import '../../state/app_scope.dart';

class WifiEditSheet extends StatefulWidget {
  const WifiEditSheet({super.key, required this.network});

  final WifiNetwork network;

  @override
  State<WifiEditSheet> createState() => _WifiEditSheetState();
}

class _WifiEditSheetState extends State<WifiEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ssid;
  late final TextEditingController _password;
  late WifiSecurity _security;
  bool _obscure = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ssid = TextEditingController(text: widget.network.ssid);
    _password = TextEditingController(text: widget.network.password);
    _security = widget.network.security;
  }

  @override
  void dispose() {
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  String get _securityHelp => switch (_security) {
        WifiSecurity.wpa2Wpa3 =>
          'Modern devices can use WPA3; older devices can fall back to WPA2.',
        WifiSecurity.wpa3 =>
          'The strongest option here. Older devices may not connect.',
        WifiSecurity.wpa2 => 'Works with older devices. Less strong than WPA3.',
        WifiSecurity.open =>
          'No password. Anyone in range can join. Not recommended.',
      };

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final updated = widget.network.copyWith(
      ssid: _ssid.text.trim(),
      security: _security,
      password: _security.requiresPassword ? _password.text : '',
    );

    try {
      await AppScope.of(context).updateNetwork(updated);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = routerErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final network = widget.network;
    final title = network.isGuest
        ? 'Edit guest network'
        : 'Edit ${network.band.label} network';

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: context.texts.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Saving disconnects devices on this network until they '
                'reconnect with the new details.',
                style: context.texts.bodySmall?.copyWith(
                  color: context.muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _ssid,
                maxLength: 32,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Network name (SSID)',
                  counterText: '',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Enter a network name.';
                  if (text.length > 32) {
                    return 'Keep the name to 32 characters or fewer.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<WifiSecurity>(
                initialValue: _security,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Security'),
                items: [
                  for (final security in WifiSecurity.values)
                    DropdownMenuItem(
                      value: security,
                      child: Text(
                        security.shortLabel,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _saving
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() => _security = value);
                      },
              ),
              const SizedBox(height: 6),
              Text(
                _securityHelp,
                style: context.texts.bodySmall?.copyWith(
                  color: context.muted,
                  height: 1.4,
                ),
              ),
              if (_security.requiresPassword) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  maxLength: 63,
                  obscureText: _obscure,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    helperText: '8 to 63 characters.',
                    counterText: '',
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (value) {
                    final text = value ?? '';
                    if (text.isEmpty) return 'Enter a password.';
                    if (text.length < 8) {
                      return 'Use at least 8 characters.';
                    }
                    if (text.length > 63) {
                      return 'Use 63 characters or fewer.';
                    }
                    return null;
                  },
                ),
              ] else ...[
                const SizedBox(height: 14),
                _InlineError(
                  message:
                      'Open networks have no password. Anyone in range can '
                      'join this network.',
                  tone: _InlineTone.warning,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 14),
                _InlineError(message: _error!),
              ],
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _saving ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save changes'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _InlineTone { warning, error }

class _InlineError extends StatelessWidget {
  const _InlineError({
    required this.message,
    this.tone = _InlineTone.error,
  });

  final String message;
  final _InlineTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = tone == _InlineTone.error
        ? colors.errorContainer
        : (context.isDark
            ? const Color(0xFF2B2114)
            : const Color(0xFFF7EBD3));
    final foreground = tone == _InlineTone.error
        ? colors.onErrorContainer
        : (context.isDark
            ? const Color(0xFFF0D29B)
            : const Color(0xFF5A3B07));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            tone == _InlineTone.error
                ? Icons.error_outline
                : Icons.warning_amber_outlined,
            size: 18,
            color: foreground,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: context.texts.bodySmall?.copyWith(
                color: foreground,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
