import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/core/error/app_exception.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/core/utils/input_formatters.dart';
import 'package:tripquickly/features/authentication/data/auth_repository.dart';
import 'package:tripquickly/features/authentication/screens/login_screen.dart';
import 'package:tripquickly/features/home/home_screen.dart';
import 'package:tripquickly/shared/models/country.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_lottie.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

/// Records calls, and accepts only the OTP 1234.
class _FakeAuth implements AuthRepository {
  final calls = <String>[];

  void _check(String otp) {
    if (otp != '1234') throw const AppException('Wrong OTP.');
  }

  @override
  Future<void> logIn({required String phone, required String password}) async =>
      calls.add('logIn $phone $password');

  @override
  Future<void> sendOtp(String phone) async => calls.add('sendOtp $phone');

  @override
  Future<void> logInWithOtp({
    required String phone,
    required String otp,
  }) async {
    _check(otp);
    calls.add('logInWithOtp $phone');
  }

  @override
  Future<void> register({
    required String name,
    required String phone,
    required String password,
    required String otp,
    String? referralCode,
  }) async {
    _check(otp);
    calls.add('register $name $phone $referralCode');
  }

  bool closesGooglePicker = false;

  @override
  Future<GoogleAccount?> continueWithGoogle({String? referralCode}) async {
    calls.add('google $referralCode');
    if (closesGooglePicker) return null;
    return (name: 'Test Traveller', email: 'test@example.com');
  }

  @override
  Future<void> verifyResetOtp({
    required String phone,
    required String otp,
  }) async => _check(otp);

  @override
  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String password,
  }) async => calls.add('resetPassword $phone $otp $password');
}

const _phone = '9876543210';

Finder _field(String hint) =>
    find.ancestor(of: find.text(hint), matching: find.byType(TextFormField));

/// The slide button with this label.
Finder _slide(String label) => find.widgetWithText(SlideButton, label);

void main() {
  late _FakeAuth auth;

  setUp(() => authRepository = auth = _FakeAuth());
  tearDown(() => authRepository = const DemoAuthRepository());

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const LoginScreen(),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Taps [text], or slides it if it is a slide button.
  Future<void> tap(WidgetTester tester, String text) async {
    final slide = _slide(text);
    if (slide.evaluate().isNotEmpty) {
      await tester.ensureVisible(slide);
      await tester.pump();
      await tester.drag(slide, const Offset(500, 0));
      await settle(tester);
      return;
    }
    await tester.ensureVisible(find.text(text).last);
    await tester.pump();
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<void> enterOtp(WidgetTester tester, String otp) async {
    await tester.enterText(find.byType(TextField).last, otp);
    await tap(tester, 'Verify & Continue');
  }

  Future<void> fillRegistration(WidgetTester tester) async {
    await open(tester);
    await tap(tester, 'Create Account');
    await tester.enterText(_field('Your full name'), 'Test Traveller');
    await tester.enterText(_field('10-digit number').last, _phone);
    await tester.enterText(
      _field('8+ characters, letters and numbers'),
      'travel123',
    );
  }

  testWidgets('login opens on the OTP option', (tester) async {
    await open(tester);
    expect(_slide('Login with OTP'), findsOneWidget);
    expect(_field('Enter your password'), findsNothing);
  });

  testWidgets('password login checks the form, then opens home', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Login with password instead');
    await tap(tester, 'Login');
    expect(
      find.text('Please enter a valid 10-digit mobile number.'),
      findsOneWidget,
    );
    expect(find.text('Please enter your password.'), findsOneWidget);
    expect(auth.calls, isEmpty);

    await tester.enterText(_field('10-digit number'), '+91 98765 43210');
    await tester.enterText(_field('Enter your password'), 'secret');
    await tap(tester, 'Login');
    expect(auth.calls, ['logIn $_phone secret']);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('OTP login rejects a wrong code and accepts the right one', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(_field('10-digit number'), _phone);
    await tap(tester, 'Login with OTP');
    expect(find.text('+91 98765 43210'), findsOneWidget);

    await enterOtp(tester, '12');
    expect(find.text('Please enter the 4-digit OTP.'), findsOneWidget);
    await enterOtp(tester, '9999');
    expect(find.text('Wrong OTP.'), findsOneWidget);
    await enterOtp(tester, '1234');
    expect(auth.calls, ['sendOtp $_phone', 'logInWithOtp $_phone']);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('India is chosen first, and another country can be', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('+91'), findsOneWidget);
    expect(find.text(Country.india.flag), findsOneWidget);
    await tester.enterText(_field('10-digit number'), _phone);

    await tap(tester, '+91');
    await tester.enterText(find.byType(TextField).last, 'emirates');
    await settle(tester);
    await tap(tester, 'United Arab Emirates (UAE)');
    expect(find.text('+971'), findsOneWidget);
    expect(find.text('+91'), findsNothing);

    await tester.enterText(find.byType(TextFormField), '5012');
    await tap(tester, 'Login with OTP');
    expect(find.textContaining('valid mobile number for'), findsOneWidget);
    expect(auth.calls, isEmpty);
    await tester.enterText(find.byType(TextFormField), '050 123 4567');
    await tap(tester, 'Login with OTP');
    expect(auth.calls, ['sendOtp +971501234567']);
    expect(find.text('+971 501234567'), findsOneWidget);
  });

  testWidgets('countries are found by code, and registration sends it', (
    tester,
  ) async {
    await fillRegistration(tester);
    await tap(tester, '+91');
    await tester.enterText(find.byType(TextField).last, '+977');
    await settle(tester);
    await tap(tester, 'Nepal');
    await tap(tester, 'Create Account');
    await enterOtp(tester, '1234');
    expect(auth.calls.last, 'register Test Traveller +977$_phone null');
    expect(session.profile.phone, '+977$_phone');
  });

  testWidgets('the country goes on to forgot password', (tester) async {
    await open(tester);
    await tap(tester, 'Login with password instead');
    await tap(tester, '+91');
    await tester.enterText(find.byType(TextField).last, 'canada');
    await settle(tester);
    await tap(tester, 'Canada');
    await tap(tester, 'Forgot Password?');
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('\u{1F1E8}\u{1F1E6}'), findsOneWidget);
  });

  testWidgets('OTP can be resent only after 30 seconds', (tester) async {
    await open(tester);
    await tester.enterText(_field('10-digit number'), _phone);
    await tap(tester, 'Login with OTP');
    expect(find.text('Resend OTP'), findsNothing);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tap(tester, 'Resend OTP');
    expect(auth.calls, ['sendOtp $_phone', 'sendOtp $_phone']);
    expect(find.textContaining('A new OTP has been sent'), findsOneWidget);
    expect(find.text('Resend OTP'), findsNothing);
  });

  testWidgets('registration sends the referral code', (tester) async {
    await fillRegistration(tester);
    await tap(tester, 'I have a referral code');
    await tap(tester, 'Create Account');
    expect(
      find.text('Please enter your referral code, or untick the box.'),
      findsOneWidget,
    );
    expect(auth.calls, isEmpty);

    await tester.enterText(_field('8-character referral code'), 'tq-ab 1234');
    await tap(tester, 'Create Account');
    await enterOtp(tester, '1234');
    expect(auth.calls.last, 'register Test Traveller $_phone TQAB1234');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Google signs in without the form', (tester) async {
    await open(tester);
    auth.closesGooglePicker = true;
    await tap(tester, 'Sign in with Google');
    expect(find.byType(LoginScreen), findsOneWidget);

    auth.closesGooglePicker = false;
    await tap(tester, 'Sign in with Google');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(session.profile.fullName, 'Test Traveller');
    expect(session.profile.email, 'test@example.com');
  });

  testWidgets('Google sign-up checks and sends the referral code', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Create Account');
    await tap(tester, 'I have a referral code');
    await tap(tester, 'Sign up with Google');
    expect(auth.calls, isEmpty);
    await tester.enterText(_field('8-character referral code'), 'TQAB1234');
    await tap(tester, 'Sign up with Google');
    expect(auth.calls, ['google TQAB1234']);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Create Account sits in the top right corner', (tester) async {
    await open(tester);
    final button = tester.getRect(find.text('Create Account'));
    final width = tester.getSize(find.byType(LoginScreen)).width;
    expect(button.top, lessThan(48));
    expect(width - button.right, lessThan(32));
  });

  testWidgets('the back button is at the left edge and returns to login', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Create Account');
    expect(tester.getTopLeft(find.byType(BackButton)).dx, lessThan(16));
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('an unticked referral code is not sent', (tester) async {
    await fillRegistration(tester);
    await tap(tester, 'I have a referral code');
    await tester.enterText(_field('8-character referral code'), 'TQAB1234');
    await tap(tester, 'I have a referral code');
    await tap(tester, 'Create Account');
    await enterOtp(tester, '1234');
    expect(auth.calls.last, 'register Test Traveller $_phone null');
  });

  testWidgets('forgot password runs through to a new password', (tester) async {
    await open(tester);
    await tester.enterText(_field('10-digit number'), _phone);
    await tap(tester, 'Login with password instead');
    await tap(tester, 'Forgot Password?');
    await tap(tester, 'Send OTP');
    await enterOtp(tester, '1234');

    await tester.enterText(
      _field('8+ characters, letters and numbers'),
      'holiday22',
    );
    await tester.enterText(_field('Type it again'), 'holiday23');
    await tap(tester, 'Save Password');
    expect(find.text('The two passwords do not match.'), findsOneWidget);
    await tester.enterText(_field('Type it again'), 'holiday22');
    await tap(tester, 'Save Password');
    expect(auth.calls.last, 'resetPassword $_phone 1234 holiday22');

    await tap(tester, 'Back to Login');
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('a new password is rated while typing', (tester) async {
    await open(tester);
    await tap(tester, 'Create Account');
    for (final (password, rating) in [
      ('abc', 'Weak'),
      ('travel123', 'Good'),
      ('Travel#123', 'Strong'),
    ]) {
      await tester.enterText(
        _field('8+ characters, letters and numbers'),
        password,
      );
      await tester.pump();
      expect(find.text(rating), findsOneWidget);
    }
  });

  testWidgets('the main button sinks while it is held', (tester) async {
    await open(tester);
    await tester.pump(const Duration(milliseconds: 100));
    final label = find.text('Login with OTP');
    final up = tester.getCenter(label).dy;
    final finger = await tester.startGesture(tester.getCenter(label));
    await settle(tester);
    expect(tester.getCenter(label).dy, greaterThan(up + 2));
    await finger.cancel();
    await settle(tester);
    await settle(tester);
    expect(tester.getCenter(label).dy, closeTo(up, 0.5));
  });

  testWidgets('submits only when slid far enough', (tester) async {
    await open(tester);
    await tester.enterText(_field('10-digit number'), _phone);
    final slide = _slide('Login with OTP');
    await tester.tap(slide);
    await settle(tester);
    await tester.drag(slide, const Offset(150, 0));
    await settle(tester);
    expect(auth.calls, isEmpty);
    await tester.drag(slide, const Offset(500, 0));
    await settle(tester);
    expect(auth.calls, ['sendOtp $_phone']);
  });

  testWidgets('slide button text is centred on the button', (tester) async {
    await open(tester);
    await tap(tester, 'Login with password instead');
    final button = _slide('Login');
    final label = find.descendant(of: button, matching: find.text('Login'));
    expect(
      tester.getCenter(label).dx,
      closeTo(tester.getCenter(button).dx, 0.5),
    );
  });

  testWidgets('the handle moves to the end however work starts', (
    tester,
  ) async {
    Widget button(String? busyLabel) => MaterialApp(
      home: Scaffold(
        body: SlideButton(
          label: 'Login',
          busyLabel: busyLabel,
          onSubmitted: () {},
        ),
      ),
    );
    await tester.pumpWidget(button(null));
    await tester.pumpWidget(button('Logging in...'));
    await settle(tester);
    final spinner = find.byType(CircularProgressIndicator);
    expect(tester.getCenter(spinner).dx, greaterThan(700));
  });

  testWidgets('a screen reader submits without sliding', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await tester.enterText(_field('10-digit number'), _phone);
    tester.semantics.tap(find.semantics.byLabel('Login with OTP'));
    await settle(tester);
    expect(auth.calls, ['sendOtp $_phone']);
    handle.dispose();
  });

  testWidgets('every step has its own animation', (tester) async {
    await open(tester);
    void shows(String asset) => expect(
      find.byWidgetPredicate((w) => w is AppLottie && w.asset == asset),
      findsOneWidget,
    );
    shows(LottieAssets.authLogin);
    await tap(tester, 'Create Account');
    shows(LottieAssets.authRegister);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tap(tester, 'Login with password instead');
    await tap(tester, 'Forgot Password?');
    shows(LottieAssets.authForgot);
    await tester.enterText(_field('10-digit number').last, _phone);
    await tap(tester, 'Send OTP');
    shows(LottieAssets.authOtp);
    await enterOtp(tester, '1234');
    shows(LottieAssets.authReset);
  });

  test('phone numbers are cleaned however they are pasted', () {
    for (final (input, output) in [
      ('+91 98765 43210', _phone),
      ('098765 43210', _phone),
      ('98765432109', _phone),
      ('91234', '91234'),
    ]) {
      final value = const PhoneFormatter().formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: input,
          selection: TextSelection.collapsed(offset: input.length),
        ),
      );
      expect(value.text, output);
    }
  });

  test('numbers of every country are read back', () {
    for (final country in Country.all) {
      expect(country.minDigits, inInclusiveRange(5, country.maxDigits));
      final digits = '7' * country.maxDigits;
      expect(country.accepts(digits), isTrue, reason: country.name);
      expect(country.accepts(digits.substring(0, 4)), isFalse);
      final (found, rest) = PhoneNumber.split(
        PhoneNumber.join(country, digits),
      );
      expect((found.code, rest), (country.code, digits));
    }
    expect(PhoneNumber.display(_phone), '+91 98765 43210');
    expect(PhoneNumber.display(''), '');
    expect(Country.all.map((c) => c.iso).toSet().length, Country.all.length);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, textScale: 2);
    await tap(tester, 'Create Account');
    await tap(tester, 'I have a referral code');
    expect(find.text('8-character referral code'), findsOneWidget);
  });
}
