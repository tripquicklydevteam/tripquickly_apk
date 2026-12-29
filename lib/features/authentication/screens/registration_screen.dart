import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/core/routing/smooth_page_transitions.dart';
import 'package:tripquickly/core/utils/validators.dart';
import 'package:tripquickly/features/authentication/data/auth_repository.dart';
import 'package:tripquickly/features/authentication/screens/login_screen.dart';
import 'package:tripquickly/features/authentication/screens/otp_screen.dart';
import 'package:tripquickly/features/authentication/widgets/auth_fields.dart';
import 'package:tripquickly/features/authentication/widgets/auth_form_state.dart';
import 'package:tripquickly/features/authentication/widgets/auth_scaffold.dart';
import 'package:tripquickly/features/authentication/widgets/google_button.dart';
import 'package:tripquickly/features/authentication/widgets/terms_note.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

/// Creates an account, optionally with a friend's referral code. The account
/// is made only after the mobile number is verified by OTP.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen>
    with AuthFormState<RegistrationScreen> {
  final _name = TextEditingController();
  final _phone = PhoneController();
  final _password = TextEditingController();
  final _referral = TextEditingController();
  bool _hasReferral = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    _referral.dispose();
    super.dispose();
  }

  void _setReferral(bool isOpen) {
    setState(() => _hasReferral = isOpen);
    if (!isOpen) _referral.clear();
  }

  Future<void> _submit() async {
    if (!validate()) return;
    final name = _name.text.trim();
    final phone = _phone.phone;
    final password = _password.text;
    final referralCode = _hasReferral ? _referral.text : null;

    final sent = await run(
      'Sending OTP...',
      () => authRepository.sendOtp(phone),
    );
    if (!sent || !mounted) return;
    Navigator.of(context).push(
      smoothRoute(
        OtpScreen(
          phone: phone,
          onVerify: (otp) => authRepository.register(
            name: name,
            phone: phone,
            password: password,
            otp: otp,
            referralCode: referralCode,
          ),
          onVerified: (context) {
            session.signIn(phone: phone, name: name, referral: referralCode);
            openHome(context);
          },
        ),
      ),
    );
  }

  /// Needs none of the form, except the referral code if there is one.
  Future<void> _signUpWithGoogle() async {
    FocusScope.of(context).unfocus();
    final referralCode = _hasReferral ? _referral.text : null;
    if (referralCode != null) {
      final problem = Validators.referralCode(referralCode);
      if (problem != null) {
        setState(() => error = problem);
        return;
      }
    }
    GoogleAccount? account;
    final done = await run(
      'Signing up with Google...',
      () async => account = await authRepository.continueWithGoogle(
        referralCode: referralCode,
      ),
    );
    final user = account;
    if (!done || user == null || !mounted) return;
    session.signIn(
      phone: '',
      name: user.name,
      email: user.email,
      referral: referralCode,
    );
    openHome(context);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      headline: 'Join us and see more of the world.',
      highlight: 'more of the world',
      animation: LottieAssets.authRegister,
      title: 'Create Account',
      subtitle: const Text('Join TripQuickly and start planning your trip.'),
      headerAction: AuthHeaderAction(
        question: 'Already have an account?',
        action: 'Login',
        onPressed: () => Navigator.of(context).pop(),
      ),
      children: [
        Form(
          key: formKey,
          autovalidateMode: autovalidate,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NameField(controller: _name),
                PhoneField(controller: _phone),
                PasswordField(
                  controller: _password,
                  validator: Validators.newPassword,
                  hint: '8+ characters, letters and numbers',
                  isNew: true,
                  showsStrength: true,
                  textInputAction: TextInputAction.done,
                ),
                ReferralField(
                  controller: _referral,
                  isOpen: _hasReferral,
                  onChanged: _setReferral,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        FormError(error),
        SlideButton(
          isLively: true,
          label: 'Create Account',
          busyLabel: busyLabel,
          onSubmitted: _submit,
        ),
        GoogleSection(
          divider: 'Or sign up with',
          label: 'Sign up with Google',
          onPressed: busyLabel != null ? null : _signUpWithGoogle,
        ),
        const SizedBox(height: 20),
        const TermsNote(action: 'creating an account'),
      ],
    );
  }
}
