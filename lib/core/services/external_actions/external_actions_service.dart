import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Service managing all external-facing application intents (such as mailto support,
/// native social shares, and Play Store ratings) to keep screen widgets fully testable.
class ExternalActionsService {
  const ExternalActionsService();

  /// Launches the default system email client to email support.
  /// Copies the email address to clipboard if launching fails.
  Future<bool> contactSupport() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@staysathi.in',
      query: 'subject=StaySathi App Support & Feedback',
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        return await launchUrl(emailUri);
      }
    } catch (_) {
      // Fallback
    }

    // Fallback: Copy email to clipboard
    await Clipboard.setData(const ClipboardData(text: 'support@staysathi.in'));
    return false;
  }

  /// Triggers the system native sharing panel with a promotion link.
  Future<void> shareApp() async {
    const shareMessage = 
        'Find verified ashrams, dharamshalas, and affordable temple stays across India with StaySathi. Download the app today!';
    await SharePlus.instance.share(
      ShareParams(text: shareMessage),
    );
  }

  /// Launches the Play Store details page or a mock storefront URL.
  Future<bool> rateApp() async {
    final Uri rateUri = Uri.parse('https://play.google.com/store/apps/details?id=in.staysathi');
    try {
      if (await canLaunchUrl(rateUri)) {
        return await launchUrl(rateUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // Fallback
    }
    return false;
  }
}

/// Provider exposing the [ExternalActionsService].
final externalActionsServiceProvider = Provider<ExternalActionsService>((ref) {
  return const ExternalActionsService();
});
