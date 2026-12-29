import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/error/app_exception.dart';

/// What every sign-in form shares: validating, running one request at a time,
/// and showing its error.
mixin AuthFormState<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();

  /// Errors appear only after the first attempt, then update while typing.
  AutovalidateMode autovalidate = AutovalidateMode.disabled;

  String? busyLabel;
  String? error;

  bool validate() {
    FocusScope.of(context).unfocus();
    if (formKey.currentState!.validate()) return true;
    setState(() => autovalidate = AutovalidateMode.onUserInteraction);
    return false;
  }

  /// Runs [action] and reports whether it worked and the screen is still open.
  Future<bool> run(String label, Future<void> Function() action) async {
    if (busyLabel != null) return false;
    setState(() {
      busyLabel = label;
      error = null;
    });
    String? failure;
    try {
      await action();
    } on AppException catch (e) {
      failure = e.message;
    } on Exception catch (e) {
      debugPrint('Sign-in request failed: $e');
      failure = 'Something went wrong. Please try again.';
    }
    if (!mounted) return false;
    setState(() {
      busyLabel = null;
      error = failure;
    });
    return failure == null;
  }
}
