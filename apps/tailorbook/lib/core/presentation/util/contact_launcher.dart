import 'package:url_launcher/url_launcher.dart';

/// Opens WhatsApp or the dialer with a prepared message. Nothing is sent by
/// the app itself: the tailor reviews and taps send, so no server or
/// WhatsApp Business account is needed.
abstract final class ContactLauncher {
  /// Digits only, with [dialCode] added when the number is local
  /// (`0300…` → `92300…`).
  static String normalize(String phone, {String dialCode = ''}) {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (phone.trim().startsWith('+')) return digits;
    if (digits.startsWith('00')) return digits.substring(2);
    if (digits.startsWith('0') && dialCode.isNotEmpty) {
      digits = '$dialCode${digits.substring(1)}';
    }
    return digits;
  }

  /// `false` when no app could open it.
  static Future<bool> whatsApp(
    String phone,
    String message, {
    String dialCode = '',
  }) {
    final number = normalize(phone, dialCode: dialCode);
    final uri = Uri.https('wa.me', '/$number', {'text': message});
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> call(String phone) =>
      launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(' ', '')));

  static Future<bool> sms(String phone, String message) => launchUrl(
    Uri(scheme: 'sms', path: phone, queryParameters: {'body': message}),
  );
}
