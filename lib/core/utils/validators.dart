import 'package:tripquickly/shared/models/country.dart';

/// Form checks shared with the website, with the same wording.
///
/// Each returns an error message, or null when the value is fine.
abstract final class Validators {
  static const referralLength = 8;
  static const otpLength = 4;
  static const minPasswordLength = 8;

  static String? name(String? value) =>
      (value ?? '').trim().length < 2 ? 'Please enter your full name.' : null;

  static String? phone(String? value, [Country country = Country.india]) {
    if (country.accepts(value ?? '')) return null;
    return country == Country.india
        ? 'Please enter a valid 10-digit mobile number.'
        : 'Please enter a valid mobile number for ${country.name}.';
  }

  static String? password(String? value) =>
      (value ?? '').isEmpty ? 'Please enter your password.' : null;

  static String? newPassword(String? value) {
    final text = value ?? '';
    final isStrong =
        text.length >= minPasswordLength &&
        text.contains(RegExp('[A-Za-z]')) &&
        text.contains(RegExp('[0-9]'));
    return isStrong
        ? null
        : 'Use at least $minPasswordLength characters, with a letter and a '
              'number.';
  }

  static String? referralCode(String? value) {
    final length = (value ?? '').length;
    if (length == referralLength) return null;
    return length == 0
        ? 'Please enter your referral code, or untick the box.'
        : 'Referral code must be $referralLength letters or numbers.';
  }
}
