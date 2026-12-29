import 'package:tripquickly/core/error/app_exception.dart';

typedef GoogleAccount = ({String name, String email});

/// Everything the sign-in screens need from the server.
///
/// Methods throw an [AppException] with a message to show when they fail.
abstract interface class AuthRepository {
  Future<void> logIn({required String phone, required String password});

  Future<void> sendOtp(String phone);

  Future<void> logInWithOtp({required String phone, required String otp});

  Future<void> register({
    required String name,
    required String phone,
    required String password,
    required String otp,
    String? referralCode,
  });

  /// Signs in with the Google account the customer picks, creating their
  /// TripQuickly account the first time. Null if they close the picker.
  Future<GoogleAccount?> continueWithGoogle({String? referralCode});

  /// Checks a password-reset OTP before the new password is asked for.
  Future<void> verifyResetOtp({required String phone, required String otp});

  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String password,
  });
}

/// Stand-in until the backend is ready, like the website's demo login.
///
/// NOT SECURE: no SMS is sent, any password or 4-digit OTP is
/// accepted, and the Google button signs in without contacting Google.
/// Nothing is stored. Must be replaced before release.
class DemoAuthRepository implements AuthRepository {
  const DemoAuthRepository();

  Future<void> _wait() => Future.delayed(const Duration(milliseconds: 600));

  @override
  Future<void> logIn({required String phone, required String password}) =>
      _wait();

  @override
  Future<void> sendOtp(String phone) => _wait();

  @override
  Future<void> logInWithOtp({required String phone, required String otp}) =>
      _wait();

  @override
  Future<void> register({
    required String name,
    required String phone,
    required String password,
    required String otp,
    String? referralCode,
  }) => _wait();

  // TODO(backend): needs a Google client ID and a server endpoint that checks
  // the ID token Google returns.
  @override
  Future<GoogleAccount?> continueWithGoogle({String? referralCode}) async {
    await _wait();
    return (name: '', email: '');
  }

  @override
  Future<void> verifyResetOtp({required String phone, required String otp}) =>
      _wait();

  @override
  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String password,
  }) => _wait();
}

// TODO(backend): use the real API here.
AuthRepository authRepository = const DemoAuthRepository();
