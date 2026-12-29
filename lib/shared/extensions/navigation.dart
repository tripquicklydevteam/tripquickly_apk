import 'package:material_ui/material_ui.dart';

extension OpenScreen on BuildContext {
  Future<T?> open<T>(Widget screen) =>
      Navigator.of(this).push<T>(MaterialPageRoute<T>(builder: (_) => screen));

  void showMessage(String message) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
