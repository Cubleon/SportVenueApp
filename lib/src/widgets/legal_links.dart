import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'shared_widgets.dart';

/// Addresses of the documents the stores ask for, set when the app is built:
/// `--dart-define=PRIVACY_URL=https://…`, `TERMS_URL=https://…`,
/// `SUPPORT_URL=mailto:…` or `https://…`.
///
/// Empty until the pages exist. A link to a page that is not there is worse
/// than no link, so every row and button below hides itself while its
/// address is empty.
class LegalLinks {
  const LegalLinks._();

  static const String privacyUrl = String.fromEnvironment('PRIVACY_URL');
  static const String termsUrl = String.fromEnvironment('TERMS_URL');
  static const String supportUrl = String.fromEnvironment('SUPPORT_URL');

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

/// «Условия сервиса · Политика конфиденциальности» under a consent line.
/// Draws nothing while neither address is set.
class LegalDocumentLinks extends StatelessWidget {
  const LegalDocumentLinks({super.key, this.alignment = WrapAlignment.start});

  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    if (!LegalLinks.hasDocuments) {
      return const SizedBox.shrink();
    }
    final style = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      minimumSize: const Size(0, 44),
      tapTargetSize: MaterialTapTargetSize.padded,
      foregroundColor: context.colors.accent,
      textStyle: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w700),
    );
    return Wrap(
      alignment: alignment,
      spacing: 8,
      children: [
        if (LegalLinks.termsUrl.isNotEmpty)
          TextButton(
            key: const ValueKey('terms-link'),
            style: style,
            onPressed: () => openExternalLink(context, LegalLinks.termsUrl),
            child: Text(context.l10n.termsOfService),
          ),
        if (LegalLinks.privacyUrl.isNotEmpty)
          TextButton(
            key: const ValueKey('privacy-link'),
            style: style,
            onPressed: () => openExternalLink(context, LegalLinks.privacyUrl),
            child: Text(context.l10n.privacyPolicy),
          ),
      ],
    );
  }
}
