import 'package:material_ui/material_ui.dart';

/// Whether to use Apple's own controls.
bool isCupertino(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};
