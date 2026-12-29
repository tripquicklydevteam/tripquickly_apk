import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';

/// Opens the phone, WhatsApp, email or map app. Copies the text instead when the
/// device has no app for it.
abstract final class ContactLauncher {
  static const _channel = MethodChannel('tripquickly/links');

  static Future<void> call(BuildContext context, String phone) =>
      _open(context, 'tel:+91$phone', copy: '+91 $phone');

  static Future<void> whatsApp(BuildContext context, String phone) =>
      _open(context, 'https://wa.me/91$phone', copy: '+91 $phone');

  static Future<void> email(BuildContext context, String address) =>
      _open(context, 'mailto:$address', copy: address);

  static Future<void> shareOnWhatsApp(BuildContext context, String text) =>
      _open(
        context,
        'https://wa.me/?text=${Uri.encodeComponent(text)}',
        copy: text,
      );

  static Future<void> showOnMap(BuildContext context, String place) => _open(
    context,
    'https://www.google.com/maps/search/?api=1'
    '&query=${Uri.encodeComponent(place)}',
    copy: place,
  );

  static Future<void> directionsTo(BuildContext context, String place) => _open(
    context,
    'https://www.google.com/maps/dir/?api=1'
    '&destination=${Uri.encodeComponent(place)}',
    copy: place,
  );

  static Future<void> website(BuildContext context, String url) =>
      _open(context, url, copy: url);

  static Future<void> copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) context.showMessage('Copied: $text');
  }

  static Future<void> _open(
    BuildContext context,
    String uri, {
    required String copy,
  }) async {
    var opened = false;
    try {
      opened = await _channel.invokeMethod<bool>('open', uri) ?? false;
    } on MissingPluginException {
      // Only Android has the native side so far.
    }
    if (!opened && context.mounted) await ContactLauncher.copy(context, copy);
  }
}
