import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class PasswordLoginForm extends StatefulWidget {
  const PasswordLoginForm({
    super.key,
    required this.onLogin,
    required this.onBusyChanged,
  });

  final Future<String?> Function(String login, String password) onLogin;
  final ValueChanged<bool> onBusyChanged;

  @override
  State<PasswordLoginForm> createState() => _PasswordLoginFormState();
}

class _PasswordLoginFormState extends State<PasswordLoginForm> {
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _visible = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    widget.onBusyChanged(true);
    String? error;
    try {
      error = await widget.onLogin(_login.text.trim(), _password.text);
    } catch (_) {
      error = 'Не удалось войти. Попробуйте ещё раз.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    widget.onBusyChanged(false);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const ValueKey('login-field'),
            controller: _login,
            enabled: !_busy,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username],
            decoration: const InputDecoration(labelText: 'Логин'),
            validator: (value) =>
                (value?.trim() ?? '').isEmpty ? 'Введите логин' : null,
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('password-field'),
            controller: _password,
            enabled: !_busy,
            obscureText: !_visible,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: 'Пароль',
              suffixIcon: IconButton(
                tooltip: _visible ? 'Скрыть пароль' : 'Показать пароль',
                onPressed: _busy
                    ? null
                    : () => setState(() => _visible = !_visible),
                icon: Icon(
                  _visible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Введите пароль' : null,
            onChanged: (_) => setState(() => _error = null),
            onFieldSubmitted: (_) => _signIn(),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            key: const ValueKey('login-submit'),
            label: _busy ? 'Входим…' : 'Войти',
            isLoading: _busy,
            onPressed: _signIn,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
