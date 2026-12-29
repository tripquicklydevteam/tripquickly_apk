import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/core/routing/flight_route.dart';
import 'package:tripquickly/core/routing/smooth_page_transitions.dart';
import 'package:tripquickly/core/utils/validators.dart';
import 'package:tripquickly/features/authentication/data/auth_repository.dart';
import 'package:tripquickly/features/authentication/screens/forgot_password_screen.dart';
import 'package:tripquickly/features/authentication/screens/otp_screen.dart';
import 'package:tripquickly/features/authentication/screens/registration_screen.dart';
import 'package:tripquickly/features/authentication/widgets/auth_fields.dart';
import 'package:tripquickly/features/authentication/widgets/auth_form_state.dart';
import 'package:tripquickly/features/authentication/widgets/auth_scaffold.dart';
import 'package:tripquickly/features/authentication/widgets/google_button.dart';
import 'package:tripquickly/features/authentication/widgets/terms_note.dart';
import 'package:tripquickly/features/home/home_screen.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

/// Signs in with an OTP, as on the website, or with a password.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with AuthFormState<LoginScreen> {
  final _phone = PhoneController();
  final _password = TextEditingController();
  bool _useOtp = true;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validate()) return;
    final phone = _phone.phone;
    if (_useOtp) {
      final sent = await run(
        'Sending OTP...',
        () => authRepository.sendOtp(phone),
      );
      if (!sent || !mounted) return;
      Navigator.of(context).push(
        smoothRoute(
          OtpScreen(
            phone: phone,
            onVerify: (otp) =>
                authRepository.logInWithOtp(phone: phone, otp: otp),
            onVerified: (context) {
              session.signIn(phone: phone);
              openHome(context);
            },
          ),
        ),
      );
    } else {
      final loggedIn = await run(
        'Logging in...',
        () => authRepository.logIn(phone: phone, password: _password.text),
      );
      if (!loggedIn || !mounted) return;
      session.signIn(phone: phone);
      openHome(context);
    }
  }

  Future<void> _signInWithGoogle() async {
    FocusScope.of(context).unfocus();
    GoogleAccount? account;
    final done = await run(
      'Signing in with Google...',
      () async => account = await authRepository.continueWithGoogle(),
    );
    final user = account;
    if (!done || user == null || !mounted) return;
    session.signIn(phone: '', name: user.name, email: user.email);
    openHome(context);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      headline: 'Log in and get back to your next trip.',
      highlight: 'your next trip',
      animation: LottieAssets.authLogin,
      title: 'Welcome Back',
      subtitle: Text(
        _useOtp
            ? 'We will send an OTP to your mobile number.'
            : 'Log in to plan and manage your trips.',
      ),
      headerAction: AuthHeaderAction(
        question: "Don't have an account?",
        action: 'Create Account',
        onPressed: () =>
            Navigator.of(context).push(smoothRoute(const RegistrationScreen())),
      ),
      children: [
        Form(
          key: formKey,
          autovalidateMode: autovalidate,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PhoneField(
                  controller: _phone,
                  textInputAction: _useOtp
                      ? TextInputAction.done
                      : TextInputAction.next,
                  onSubmitted: _useOtp ? _submit : null,
                ),
                if (!_useOtp) ...[
                  PasswordField(
                    controller: _password,
                    validator: Validators.password,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _submit,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        smoothRoute(
                          ForgotPasswordScreen(
                            digits: _phone.text,
                            country: _phone.country,
                          ),
                        ),
                      ),
                      child: const Text('Forgot Password?'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        FormError(error),
        SlideButton(
          isLively: true,
          label: _useOtp ? 'Login with OTP' : 'Login',
          busyLabel: busyLabel,
          onSubmitted: _submit,
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: busyLabel != null
              ? null
              : () => setState(() {
                  _useOtp = !_useOtp;
                  error = null;
                }),
          icon: Icon(_useOtp ? Icons.lock_outline_rounded : Icons.sms_outlined),
          label: Text(
            _useOtp ? 'Login with password instead' : 'Login with OTP instead',
          ),
        ),
        GoogleSection(
          divider: 'Or sign in with',
          label: 'Sign in with Google',
          onPressed: busyLabel != null ? null : _signInWithGoogle,
        ),
        const SizedBox(height: 20),
        const TermsNote(action: 'logging in'),
      ],
    );
  }
}

/// Opens the home page and forgets the sign-in screens, so Back doesn't return
/// to them.
void openHome(BuildContext context) {
  Navigator.of(context)
      .pushAndRemoveUntil(flightRoute(const HomeScreen()), (_) => false);
}
