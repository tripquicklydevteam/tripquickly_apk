import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';

/// Lets the customer choose a photo from their phone. Needs no permission,
/// since the phone's own picker hands over only the chosen photo.
abstract final class PhotoPicker {
  static const _channel = MethodChannel('tripquickly/photos');
  static const _size = 512;

  /// The chosen photo, made small, or null if none was chosen.
  static Future<Uint8List?> pick(BuildContext context) async {
    try {
      final photo = await _channel.invokeMethod<Uint8List>('pick');
      return photo == null ? null : await _shrink(photo);
    } on MissingPluginException {
      // Only Android has the native side so far.
      if (context.mounted) {
        context.showMessage("Photos can't be chosen on this device yet.");
      }
    } on Exception catch (e) {
      debugPrint('Could not read the photo: $e');
      if (context.mounted) {
        context.showMessage("That photo couldn't be opened. Try another one.");
      }
    }
    return null;
  }

  static Future<Uint8List> _shrink(Uint8List photo) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(photo);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      // The shorter side fills the circle.
      getTargetSize: (width, height) => width < height
          ? ui.TargetImageSize(width: width < _size ? width : _size)
          : ui.TargetImageSize(height: height < _size ? height : _size),
    );
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    codec.dispose();
    return data!.buffer.asUint8List();
  }
}
