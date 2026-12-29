import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:tripquickly/core/utils/validators.dart';
import 'package:tripquickly/shared/models/country.dart';

/// Keeps the mobile number without the country code, however it was typed or
/// pasted: "+91 98765 43210" and "098765 43210" both become "9876543210".
class PhoneFormatter extends TextInputFormatter {
  const PhoneFormatter([this.country = Country.india]);

  final Country country;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue now,
  ) {
    var digits = now.text.replaceAll(RegExp(r'\D'), '');
    var hasCode = now.text.trimLeft().startsWith('+');
    if (digits.startsWith('00')) {
      digits = digits.substring(2);
      hasCode = true;
    }
    if ((hasCode || digits.length > country.maxDigits) &&
        digits.startsWith(country.code)) {
      digits = digits.substring(country.code.length);
    }
    if (!country.keepsZero && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return _replace(
      now,
      digits.substring(0, math.min(country.maxDigits, digits.length)),
    );
  }
}

/// Capital letters and numbers only, up to the length of a referral code.
class ReferralCodeFormatter extends TextInputFormatter {
  const ReferralCodeFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue now,
  ) {
    final code = now.text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    return _replace(
      now,
      code.substring(0, math.min(Validators.referralLength, code.length)),
    );
  }
}

TextEditingValue _replace(TextEditingValue value, String text) {
  if (text == value.text) return value;
  final cursor = math.min(math.max(value.selection.end, 0), text.length);
  // When characters were dropped mid-paste, the end is the natural place.
  final isShorter = text.length < value.text.length;
  return TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(
      offset: isShorter ? text.length : cursor,
    ),
  );
}
