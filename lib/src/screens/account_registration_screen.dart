import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../data/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class AccountRegistrationScreen extends StatefulWidget {
  const AccountRegistrationScreen({
    super.key,
    required this.onRegister,
    required this.onBack,
  });

  final Future<String?> Function(ApiRegistration registration) onRegister;
  final VoidCallback onBack;

  @override
  State<AccountRegistrationScreen> createState() =>
      _AccountRegistrationScreenState();
}

class _AccountRegistrationScreenState extends State<AccountRegistrationScreen> {
  final _form = GlobalKey<FormState>();
  final _fields = {
    for (final field in [
      'login',
      'password',
      'confirmation',
      'last-name',
      'first-name',
      'middle-name',
      'phone',
      'email',
    ])
      field: TextEditingController(),
  };
  bool _busy = false;
  bool _accepted = false;
  bool _termsAccepted = false;
  bool _consentMissing = false;
  bool _passwordVisible = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _value(String name) => _fields[name]!.text;

  String? _nameValidator(String? value, {bool required = true}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return required ? 'Заполните поле' : null;
    return text.runes.length > 80 ? 'Не более 80 символов' : null;
  }

  Widget _field(
    String name,
    String label, {
    required FormFieldValidator<String> validator,
    TextInputType? keyboard,
    List<String>? autofill,
    bool secret = false,
    bool last = false,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: ValueKey('register-$name'),
      controller: _fields[name],
      enabled: !_busy,
      obscureText: secret && !_passwordVisible,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: keyboard,
      autofillHints: autofill,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: name == 'password'
            ? IconButton(
                tooltip: _passwordVisible ? 'Скрыть пароль' : 'Показать пароль',
                onPressed: _busy
                    ? null
                    : () =>
                          setState(() => _passwordVisible = !_passwordVisible),
                icon: Icon(
                  _passwordVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              )
            : null,
      ),
      validator: validator,
      onChanged: (_) => setState(() => _error = null),
      onFieldSubmitted: last ? (_) => _register() : null,
    ),
  );

  Future<void> _register() async {
    if (_busy) return;
    final valid = _form.currentState!.validate();
    setState(() => _consentMissing = !_accepted || !_termsAccepted);
    if (!valid || !_accepted || !_termsAccepted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      error = await widget.onRegister(
        ApiRegistration(
          login: _value('login'),
          password: _value('password'),
          phone: _value('phone'),
          email: _value('email'),
          firstName: _value('first-name'),
          lastName: _value('last-name'),
          middleName: _value('middle-name'),
          consentAccepted: _accepted,
          termsAccepted: _termsAccepted,
        ),
      );
    } catch (_) {
      error = 'Не удалось зарегистрироваться. Попробуйте ещё раз.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      key: const ValueKey('account-registration-screen'),
      appBar: AppBar(
        title: const Text('Регистрация'),
        leading: BackButton(onPressed: _busy ? null : widget.onBack),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppLogo(size: 52)),
                  const SizedBox(height: 24),
                  Text('Создайте аккаунт', style: context.text.headlineSmall),
                  const SizedBox(height: 12),
                  Text(
                    'После регистрации можно входить по логину и паролю, телефону или почте. Все три способа ведут в один аккаунт.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _field(
                    'login',
                    'Логин',
                    autofill: const [AutofillHints.newUsername],
                    hint: 'От 3 до 64 латинских букв и цифр',
                    validator: (value) {
                      final login = (value ?? '').trim().toLowerCase();
                      if (!RegExp(
                        r'^[a-z0-9][a-z0-9._-]{2,63}$',
                      ).hasMatch(login)) {
                        return 'От 3 до 64 символов: a–z, 0–9, точка, дефис, _';
                      }
                      return {'admin', 'moderator', 'club'}.contains(login)
                          ? 'Этот логин недоступен'
                          : null;
                    },
                  ),
                  _field(
                    'password',
                    'Пароль',
                    secret: true,
                    autofill: const [AutofillHints.newPassword],
                    validator: (value) =>
                        (value ?? '').runes.length < 8 ||
                            (value ?? '').runes.length > 1024
                        ? 'Пароль должен содержать от 8 до 1024 символов'
                        : null,
                  ),
                  _field(
                    'confirmation',
                    'Повторите пароль',
                    secret: true,
                    autofill: const [AutofillHints.newPassword],
                    validator: (value) =>
                        value != _value('password') || (value ?? '').isEmpty
                        ? 'Пароли не совпадают'
                        : null,
                  ),
                  _field(
                    'last-name',
                    'Фамилия',
                    validator: _nameValidator,
                    autofill: const [AutofillHints.familyName],
                  ),
                  _field(
                    'first-name',
                    'Имя',
                    validator: _nameValidator,
                    autofill: const [AutofillHints.givenName],
                  ),
                  _field(
                    'middle-name',
                    'Отчество (если есть)',
                    validator: (value) =>
                        _nameValidator(value, required: false),
                    autofill: const [AutofillHints.middleName],
                  ),
                  _field(
                    'phone',
                    'Номер телефона',
                    keyboard: TextInputType.phone,
                    hint: '+7 (999) 123-45-67',
                    autofill: const [AutofillHints.telephoneNumber],
                    validator: (value) {
                      final digits = (value ?? '').replaceAll(
                        RegExp(r'\D'),
                        '',
                      );
                      return digits.length == 10 ||
                              (digits.length == 11 &&
                                  (digits.startsWith('7') ||
                                      digits.startsWith('8')))
                          ? null
                          : 'Введите российский номер телефона';
                    },
                  ),
                  _field(
                    'email',
                    'Электронная почта',
                    keyboard: TextInputType.emailAddress,
                    autofill: const [AutofillHints.email],
                    last: true,
                    validator: (value) =>
                        RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                        ).hasMatch((value ?? '').trim())
                        ? null
                        : 'Введите корректную почту',
                  ),
                  CheckboxListTile(
                    key: const ValueKey('register-consent'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      context.l10n.registrationDataConsent,
                      style: context.text.bodySmall,
                    ),
                    value: _accepted,
                    onChanged: _busy
                        ? null
                        : (value) => setState(() {
                            _accepted = value ?? false;
                            _consentMissing = false;
                          }),
                  ),
                  CheckboxListTile(
                    key: const ValueKey('register-terms'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      context.l10n.registrationTermsConsent,
                      style: context.text.bodySmall,
                    ),
                    value: _termsAccepted,
                    onChanged: _busy
                        ? null
                        : (value) => setState(() {
                            _termsAccepted = value ?? false;
                            _consentMissing = false;
                          }),
                  ),
                  _documentLink(
                    context.l10n.registrationTermsLink,
                    const String.fromEnvironment(
                      'TERMS_DOCUMENT_URL',
                      defaultValue: 'https://mestosport.ru/terms',
                    ),
                  ),
                  if (const String.fromEnvironment('CONSENT_DOCUMENT_URL') !=
                      '')
                    _documentLink(
                      context.l10n.registrationConsentLink,
                      const String.fromEnvironment('CONSENT_DOCUMENT_URL'),
                    ),
                  if (_consentMissing)
                    Text(
                      context.l10n.registrationConsentsRequired,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    key: const ValueKey('register-submit'),
                    label: _busy ? 'Регистрируем…' : 'Зарегистрироваться',
                    isLoading: _busy,
                    onPressed: _register,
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
          ),
        ),
      ),
    ),
  );

  Widget _documentLink(String label, String url) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton(
      onPressed: () async {
        final uri = Uri.tryParse(url);
        if (uri != null && uri.scheme == 'https' && await launchUrl(uri)) {
          return;
        }
        if (mounted) {
          showAppSnack(
            context,
            context.l10n.registrationDocumentUnavailable,
            tone: SnackTone.failed,
          );
        }
      },
      child: Text(label),
    ),
  );
}
