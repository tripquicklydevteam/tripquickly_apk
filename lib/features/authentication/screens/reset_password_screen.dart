import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/core/utils/validators.dart';
import 'package:tripquickly/features/authentication/data/auth_repository.dart';
import 'package:tripquickly/features/authentication/widgets/auth_fields.dart';
import 'package:tripquickly/features/authentication/widgets/auth_form_state.dart';
import 'package:tripquickly/features/authentication/widgets/auth_scaffold.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

/// Last step of a password reset. Shows a confirmation once it is done.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.phone,
    required this.otp,
  });

  final String phone;
  final String otp;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen>
    with AuthFormState<ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isDone = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validate()) return;
    final saved = await run(
      'Saving...',
      () => authRepository.resetPassword(
        phone: widget.phone,
        otp: widget.otp,
        password: _password.text,
      ),
    );
    if (saved) setState(() => _isDone = true);
  }

  /// The login screen is the first one in the stack.
  void _backToLogin() =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  @override
  Widget build(BuildContext context) => _isDone ? _done() : _form();

  Widget _form() {
    return AuthScaffold(
      headline: 'Keep your trips safe and sound.',
      highlight: 'safe and sound',
      animation: LottieAssets.authReset,
      title: 'Set New Password',
      subtitle: const Text('Choose a new password for your account.'),
      children: [
        Form(
          key: formKey,
          autovalidateMode: autovalidate,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PasswordField(
                  controller: _password,
                  validator: Validators.newPassword,
                  label: 'New Password',
                  hint: '8+ characters, letters and numbers',
                  isNew: true,
                  showsStrength: true,
                ),
                PasswordField(
                  controller: _confirm,
                  validator: (value) => value == _password.text
                      ? null
                      : 'The two passwords do not match.',
                  label: 'Confirm Password',
                  hint: 'Type it again',
                  isNew: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: _submit,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        FormError(error),
        SlideButton(
          isLively: true,
          label: 'Save Password',
          busyLabel: busyLabel,
          onSubmitted: _submit,
        ),
      ],
    );
  }

  Widget _done() {
    return AuthScaffold(
      headline: 'All set for your next trip!',
      highlight: 'next trip',
      animation: LottieAssets.authSuccess,
      title: 'Password Changed',
      subtitle: const Text('You can now log in with your new password.'),
      children: [
        GradientButton(
          isLively: true,
          label: 'Back to Login',
          onPressed: _backToLogin,
        ),
      ],
    );
  }
}
