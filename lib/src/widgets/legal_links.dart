import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'shared_widgets.dart';

/// Addresses of the documents the app links to. They default to the pages
/// the documents name for themselves on mestosport.ru (the policy says
/// «mestosport.ru/privacy», the offer «mestosport.ru/terms», and so on), so
/// the links are in place before the pages are published; a build can point
/// them elsewhere with `--dart-define=PRIVACY_URL=…` and the like.
///
/// The pages must be live before a store build: a reviewer follows them.
class LegalLinks {
  const LegalLinks._();

  static const String privacyUrl = String.fromEnvironment(
    'PRIVACY_URL',
    defaultValue: 'https://mestosport.ru/privacy',
  );
  static const String termsUrl = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: 'https://mestosport.ru/terms',
  );
  static const String consentUrl = String.fromEnvironment(
    'CONSENT_URL',
    defaultValue: 'https://mestosport.ru/consent',
  );
  static const String consentPublicUrl = String.fromEnvironment(
    'CONSENT_PUBLIC_URL',
    defaultValue: 'https://mestosport.ru/consent-public',
  );
  static const String supportUrl = String.fromEnvironment(
    'SUPPORT_URL',
    defaultValue: 'mailto:support@mestosport.ru',
  );

  static bool get hasDocuments => privacyUrl.isNotEmpty || termsUrl.isNotEmpty;
}

/// Opens [url] outside the app; says so when nothing could open it.
Future<void> openExternalLink(BuildContext context, String url) async {
  final failed = context.l10n.linkOpenFailed;
  final uri = Uri.tryParse(url);
  final opened =
      uri != null &&
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      ).catchError((_) => false);
  if (!opened && context.mounted) {
    showAppSnack(context, failed, tone: SnackTone.failed);
  }
}

/// The consent sentence above the pay button, with the documents' names in
/// it as the links. Two link lines under the sentence said the same thing a
/// second time and took a third of the screen before the payment.
class PayConsentLine extends StatefulWidget {
  const PayConsentLine({super.key});

  @override
  State<PayConsentLine> createState() => _PayConsentLineState();
}

class _PayConsentLineState extends State<PayConsentLine> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => openExternalLink(context, LegalLinks.termsUrl);
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = () => openExternalLink(context, LegalLinks.privacyUrl);

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodySmall?.copyWith(
      color: context.colors.muted,
      height: 1.45,
    );
    final link = TextStyle(
      color: context.colors.accent,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: context.colors.accent,
    );
    final l10n = context.l10n;
    return Text.rich(
      key: const ValueKey('pay-consent'),
      textAlign: TextAlign.center,
      TextSpan(
        style: style,
        children: [
          TextSpan(text: l10n.payConsentPrefix),
          TextSpan(
            text: l10n.payConsentTermsLink,
            recognizer: LegalLinks.termsUrl.isEmpty ? null : _terms,
            style: LegalLinks.termsUrl.isEmpty ? null : link,
          ),
          TextSpan(text: l10n.payConsentAnd),
          TextSpan(
            text: l10n.payConsentPrivacyLink,
            recognizer: LegalLinks.privacyUrl.isEmpty ? null : _privacy,
            style: LegalLinks.privacyUrl.isEmpty ? null : link,
          ),
        ],
      ),
    );
  }
}

/// The two ticks at sign-in. The offer and the consent to processing are two
/// documents, and since September 2025 the consent may not ride inside
/// another one (152-ФЗ, ч. 1 ст. 9), so each gets its own box and its own
/// link. Nothing is ticked in advance.
class ConsentChecks extends StatelessWidget {
  const ConsentChecks({
    super.key,
    required this.termsAccepted,
    required this.consentAccepted,
    required this.showMissing,
    required this.onTermsChanged,
    required this.onConsentChanged,
    this.keyPrefix = '',
    this.enabled = true,
  });

  final bool termsAccepted;
  final bool consentAccepted;

  /// Set after a press with a box still empty: the empty box turns red.
  final bool showMissing;
  final ValueChanged<bool> onTermsChanged;
  final ValueChanged<bool> onConsentChanged;
  final String keyPrefix;
  final bool enabled;

  bool get allAccepted => termsAccepted && consentAccepted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ConsentRow(
          key: ValueKey('${keyPrefix}terms-toggle'),
          checked: termsAccepted,
          missing: showMissing && !termsAccepted,
          enabled: enabled,
          label: context.l10n.acceptTerms,
          prefix: context.l10n.acceptTermsPrefix,
          linkText: context.l10n.acceptTermsLink,
          url: LegalLinks.termsUrl,
          boxKey: ValueKey('${keyPrefix}terms-box'),
          onChanged: onTermsChanged,
        ),
        _ConsentRow(
          key: ValueKey('${keyPrefix}consent-toggle'),
          checked: consentAccepted,
          missing: showMissing && !consentAccepted,
          enabled: enabled,
          label: context.l10n.consent,
          prefix: context.l10n.consentPrefix,
          linkText: context.l10n.consentLink,
          url: LegalLinks.consentUrl,
          boxKey: ValueKey('${keyPrefix}consent-box'),
          onChanged: onConsentChanged,
        ),
        if (showMissing && !allAccepted)
          Padding(
            padding: const EdgeInsets.only(left: 32, top: 2),
            child: Text(
              context.l10n.consentRequired,
              key: const ValueKey('consent-required'),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (LegalLinks.privacyUrl.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: TextButton(
              key: const ValueKey('privacy-link'),
              style: _linkStyle(context),
              onPressed: () => openExternalLink(context, LegalLinks.privacyUrl),
              child: Text(context.l10n.privacyPolicy),
            ),
          ),
      ],
    );
  }
}

/// Links to the documents: quiet grey, underlined so they still read as
/// links. The blue belongs to the one thing the screen asks for, the button.
ButtonStyle _linkStyle(BuildContext context) => TextButton.styleFrom(
  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
  minimumSize: const Size(0, 44),
  tapTargetSize: MaterialTapTargetSize.padded,
  foregroundColor: context.colors.muted,
  textStyle: context.text.bodySmall?.copyWith(
    fontWeight: FontWeight.w600,
    decoration: TextDecoration.underline,
    decorationColor: context.colors.muted,
  ),
);

/// One tick. The words name the document, and the document's own name in
/// them is the link to it: no separate link line under every box. A tap on
/// the rest of the row ticks the box.
class _ConsentRow extends StatefulWidget {
  const _ConsentRow({
    super.key,
    required this.checked,
    required this.missing,
    required this.enabled,
    required this.label,
    required this.prefix,
    required this.linkText,
    required this.url,
    required this.boxKey,
    required this.onChanged,
  });

  final bool checked;
  final bool missing;
  final bool enabled;

  /// The whole sentence, for the screen reader.
  final String label;
  final String prefix;
  final String linkText;
  final String url;
  final Key boxKey;
  final ValueChanged<bool> onChanged;

  @override
  State<_ConsentRow> createState() => _ConsentRowState();
}

class _ConsentRowState extends State<_ConsentRow> {
  late final TapGestureRecognizer _link = TapGestureRecognizer()
    ..onTap = () => openExternalLink(context, widget.url);

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.missing ? context.colors.error : context.colors.accent;
    final style = context.text.bodySmall?.copyWith(
      color: color,
      fontWeight: FontWeight.w600,
      height: 1.35,
    );
    return Semantics(
      checked: widget.checked,
      label: widget.label,
      child: InkWell(
        onTap: widget.enabled ? () => widget.onChanged(!widget.checked) : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusInner),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                key: widget.boxKey,
                duration: context.motion(const Duration(milliseconds: 160)),
                curve: Curves.easeOutCubic,
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: widget.checked
                      ? context.colors.accent
                      : context.colors.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  border: Border.all(
                    color: widget.checked
                        ? context.colors.accent
                        : widget.missing
                        ? context.colors.error
                        // borderStrong: the light border was 1.2:1 against
                        // the card, and a control's edge needs 3:1.
                        : context.colors.borderStrong,
                    width: widget.missing ? 2 : 1.5,
                  ),
                ),
                // The tick sits on the accent fill, so it takes the
                // accent's own contrast colour.
                child: widget.checked
                    ? Icon(
                        AppIcons.check,
                        size: 16,
                        color: context.colors.onAccent,
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      style: style,
                      children: [
                        TextSpan(text: widget.prefix),
                        TextSpan(
                          text: widget.linkText,
                          recognizer: widget.url.isEmpty ? null : _link,
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
