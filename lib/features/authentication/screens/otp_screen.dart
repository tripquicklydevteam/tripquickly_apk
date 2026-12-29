import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/core/utils/validators.dart';
import 'package:tripquickly/features/authentication/data/auth_repository.dart';
import 'package:tripquickly/features/authentication/widgets/auth_fields.dart';
import 'package:tripquickly/features/authentication/widgets/auth_form_state.dart';
import 'package:tripquickly/features/authentication/widgets/auth_scaffold.dart';
import 'package:tripquickly/features/authentication/widgets/otp_input.dart';
import 'package:tripquickly/shared/models/country.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

/// Checks the 4-digit OTP for logging in, registering or resetting a password.
class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.phone,
    required this.onVerify,
    required this.onVerified,
  });

  final String phone;

  /// Sends the OTP to the server, throwing if it is wrong.
  final Future<void> Function(String otp) onVerify;

  /// Moves on once the OTP is accepted.
  final void Function(BuildContext context) onVerified;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with AuthFormState<OtpScreen> {
  static const _resendDelay = 30;

  final _otp = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _resendDelay;
  bool _isResending = false;
  String? _info;

  String get _displayPhone => PhoneNumber.display(widget.phone);

  @override
  void initState() {
    super.initState();
    _startTimer();
    _otp.addListener(_clearError);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  void _clearError() {
    if (error != null && _otp.text.isNotEmpty) setState(() => error = null);
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _resendDelay;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  Future<void> _verify() async {
    if (_otp.text.length != Validators.otpLength) {
      setState(() => error = 'Please enter the 4-digit OTP.');
      return;
    }
    final otp = _otp.text;
    final verified = await run('Verifying...', () => widget.onVerify(otp));
    if (!mounted) return;
    if (verified) widget.onVerified(context);
  }

  Future<void> _resend() async {
    setState(() {
      _isResending = true;
      _info = null;
    });
    final sent = await run(
      'Sending OTP...',
      () => authRepository.sendOtp(widget.phone),
    );
    if (!mounted) return;
    setState(() {
      _isResending = false;
      if (!sent) return;
      _otp.clear();
      _info = 'A new OTP has been sent to $_displayPhone.';
      _startTimer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final canResend = _secondsLeft == 0 && !_isResending && busyLabel == null;

    return AuthScaffold(
      headline: 'One quick check, then you are in.',
      highlight: 'quick check',
      animation: LottieAssets.authOtp,
      title: 'Verify OTP',
      subtitle: Column(
        children: [
          const Text('Enter the 4-digit OTP sent to'),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _displayPhone,
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Edit'),
              ),
            ],
          ),
        ],
      ),
      children: [
        OtpInput(
          controller: _otp,
          hasError: error != null,
          onSubmitted: _verify,
        ),
        const SizedBox(height: 20),
        FormError(error),
        if (_info case final info? when error == null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                info,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.primary),
              ),
            ),
          ),
        SlideButton(
          isLively: true,
          label: 'Verify & Continue',
          busyLabel: busyLabel,
          onSubmitted: _verify,
        ),
        const SizedBox(height: 8),
        AuthResend(
          secondsLeft: _secondsLeft,
          onPressed: canResend ? _resend : null,
        ),
      ],
    );
  }
}

class AuthResend extends StatelessWidget {
  const AuthResend({
    super.key,
    required this.secondsLeft,
    required this.onPressed,
  });

  final int secondsLeft;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          "Didn't get the OTP?",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton(
          onPressed: onPressed,
          child: Text(
            secondsLeft > 0 ? 'Resend OTP in ${secondsLeft}s' : 'Resend OTP',
          ),
        ),
      ],
    );
  }
}
