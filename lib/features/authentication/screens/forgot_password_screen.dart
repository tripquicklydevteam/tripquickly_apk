import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/core/routing/smooth_page_transitions.dart';
import 'package:tripquickly/features/authentication/data/auth_repository.dart';
import 'package:tripquickly/features/authentication/screens/otp_screen.dart';
import 'package:tripquickly/features/authentication/screens/reset_password_screen.dart';
import 'package:tripquickly/features/authentication/widgets/auth_fields.dart';
import 'package:tripquickly/features/authentication/widgets/auth_form_state.dart';
import 'package:tripquickly/features/authentication/widgets/auth_scaffold.dart';
import 'package:tripquickly/shared/models/country.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

/// First step of a password reset: mobile number, then OTP, then new password.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.digits = '',
    this.country = Country.india,
  });

  /// Filled in already if it was typed on the login screen.
  final String digits;
  final Country country;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with AuthFormState<ForgotPasswordScreen> {
  late final _phone = PhoneController(
    digits: widget.digits,
    country: widget.country,
  );

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validate()) return;
    final phone = _phone.phone;
    final sent = await run(
      'Sending OTP...',
      () => authRepository.sendOtp(phone),
    );
    if (!sent || !mounted) return;

    var verifiedOtp = '';
    Navigator.of(context).push(
      smoothRoute(
        OtpScreen(
          phone: phone,
          onVerify: (otp) async {
            await authRepository.verifyResetOtp(phone: phone, otp: otp);
            verifiedOtp = otp;
          },
          // Replaces the OTP screen, which can't be used twice.
          onVerified: (context) => Navigator.of(context).pushReplacement(
            smoothRoute(ResetPasswordScreen(phone: phone, otp: verifiedOtp)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      headline: 'No worries, we will get you back in.',
      highlight: 'No worries',
      animation: LottieAssets.authForgot,
      title: 'Forgot Password?',
      subtitle: const Text(
        'Enter your registered mobile number. We will send you a 4-digit OTP '
        'to reset your password.',
      ),
      children: [
        Form(
          key: formKey,
          autovalidateMode: autovalidate,
          child: PhoneField(
            controller: _phone,
            textInputAction: TextInputAction.done,
            onSubmitted: _submit,
          ),
        ),
        const SizedBox(height: 8),
        FormError(error),
        SlideButton(
          isLively: true,
          label: 'Send OTP',
          busyLabel: busyLabel,
          onSubmitted: _submit,
        ),
        const SizedBox(height: 8),
        AuthSwitch(
          question: 'Remembered it?',
          action: 'Back to Login',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
