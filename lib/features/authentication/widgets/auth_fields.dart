import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/utils/input_formatters.dart';
import 'package:tripquickly/core/utils/validators.dart';
import 'package:tripquickly/shared/models/country.dart';
import 'package:tripquickly/shared/widgets/country_picker.dart';

/// Style of the sign-in fields: an icon, and the label inside the box.
InputDecoration authFieldDecoration(
  BuildContext context, {
  required String label,
  required String hint,
  IconData? icon,
  Widget? prefix,
  Widget? suffixIcon,
}) {
  final colors = Theme.of(context).colorScheme;
  final isDark = colors.brightness == Brightness.dark;
  _InsideLabelBorder border(Color color, [double width = 1]) =>
      _InsideLabelBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  final line = isDark ? AppColors.nightBorder : const Color(0xFFCFDFEA);
  return InputDecoration(
    labelText: label,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    labelStyle: TextStyle(color: colors.onSurfaceVariant),
    hintText: hint,
    hintMaxLines: 1,
    filled: true,
    fillColor: isDark ? AppColors.nightRaised : AppColors.mist,
    contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    prefixIcon: prefix ?? Icon(icon, color: colors.primary),
    suffixIcon: suffixIcon,
    border: border(line),
    enabledBorder: border(line),
    focusedBorder: border(colors.primary, 2),
    errorBorder: border(colors.error),
    focusedErrorBorder: border(colors.error, 2),
  );
}

/// An outline that keeps the label inside the box instead of on the line.
class _InsideLabelBorder extends OutlineInputBorder {
  const _InsideLabelBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  @override
  _InsideLabelBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => _InsideLabelBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is _InsideLabelBorder
      ? copyWith(borderSide: BorderSide.lerp(a.borderSide, borderSide, t))
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is _InsideLabelBorder
      ? copyWith(borderSide: BorderSide.lerp(borderSide, b.borderSide, t))
      : super.lerpTo(b, t);

  /// Leaves out the gap, which is only for a label on the line.
  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);
}

/// Space below each field.
const _fieldGap = EdgeInsets.only(bottom: 14);

class NameField extends StatelessWidget {
  const NameField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _fieldGap,
      child: TextFormField(
        controller: controller,
        validator: Validators.name,
        keyboardType: TextInputType.name,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name],
        decoration: authFieldDecoration(
          context,
          label: 'Full Name',
          hint: 'Your full name',
          icon: Icons.person_outline_rounded,
        ),
      ),
    );
  }
}

/// A mobile number and its country, which is India at first.
class PhoneController extends TextEditingController {
  PhoneController({String digits = '', this._country = Country.india})
    : super(text: digits);

  /// Takes a number as given by [phone].
  factory PhoneController.of(String phone) {
    final (country, digits) = PhoneNumber.split(phone);
    return PhoneController(digits: digits, country: country);
  }

  Country _country;
  Country get country => _country;
  set country(Country country) {
    if (country == _country) return;
    _country = country;
    // Drops the digits that are too many there.
    value = PhoneFormatter(country).formatEditUpdate(value, value);
    notifyListeners();
  }

  /// See [PhoneNumber].
  String get phone => PhoneNumber.join(country, text);
}

/// A mobile number, with the flag and code of its country in front. Tapping
/// those opens the list of countries.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final PhoneController controller;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  Future<void> _pickCountry(BuildContext context) async {
    final country = await pickCountry(context, controller.country);
    if (country != null && context.mounted) controller.country = country;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: _fieldGap,
    child: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final country = controller.country;
        return TextFormField(
          controller: controller,
          validator: (value) => Validators.phone(value, country),
          keyboardType: TextInputType.phone,
          textInputAction: textInputAction,
          onFieldSubmitted: (_) => onSubmitted?.call(),
          inputFormatters: [PhoneFormatter(country)],
          autofillHints: const [AutofillHints.telephoneNumberNational],
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
          decoration: authFieldDecoration(
            context,
            label: 'Mobile Number',
            hint: country.minDigits == country.maxDigits
                ? '${country.maxDigits}-digit number'
                : 'Mobile number',
            prefix: _CountryButton(country, onTap: () => _pickCountry(context)),
          ),
        );
      },
    ),
  );
}

/// The flag, the code and an arrow, with a thin line before the number.
class _CountryButton extends StatelessWidget {
  const _CountryButton(this.country, {required this.onTap});

  final Country country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Country code, ${country.name} ${country.dialCode}',
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: 'Change country code',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.only(left: 12, right: 10),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CountryFlag(country),
                  const SizedBox(width: 6),
                  Text(
                    country.dialCode,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 22,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 1,
                    height: 30,
                    child: ColoredBox(
                      color: colors.outline.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.validator,
    this.label = 'Password',
    this.hint = 'Enter your password',
    this.isNew = false,
    this.showsStrength = false,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final String label;
  final String hint;

  /// Whether a password is being chosen, so password managers offer to save it.
  final bool isNew;

  /// Whether to rate the password below the field.
  final bool showsStrength;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isHidden = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _fieldGap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: widget.controller,
            validator: widget.validator,
            obscureText: _isHidden,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: widget.textInputAction,
            onFieldSubmitted: (_) => widget.onSubmitted?.call(),
            autofillHints: [
              widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
            ],
            decoration: authFieldDecoration(
              context,
              label: widget.label,
              hint: widget.hint,
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                tooltip: _isHidden ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _isHidden = !_isHidden),
                icon: Icon(
                  _isHidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          if (widget.showsStrength) _PasswordStrength(widget.controller),
        ],
      ),
    );
  }
}

/// Three bars that fill as a new password gets harder to guess.
class _PasswordStrength extends StatelessWidget {
  const _PasswordStrength(this.controller);

  final TextEditingController controller;

  /// 1 is refused by the form, 2 is accepted, 3 is better.
  static int _score(String password) {
    if (Validators.newPassword(password) != null) return 1;
    final hasBothCases =
        password.contains(RegExp('[a-z]')) &&
        password.contains(RegExp('[A-Z]'));
    final hasSymbol = password.contains(RegExp('[^A-Za-z0-9]'));
    return password.length >= 12 || (hasBothCases && hasSymbol) ? 3 : 2;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final score = value.text.isEmpty ? 0 : _score(value.text);
        final isDark = colors.brightness == Brightness.dark;
        final (label, color) = switch (score) {
          1 => ('Weak', colors.error),
          2 => ('Good', colors.primary),
          _ => ('Strong', isDark ? AppColors.cyan : AppColors.success),
        };
        return AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: score == 0
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                  child: Row(
                    spacing: 6,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            height: 5,
                            decoration: ShapeDecoration(
                              color: i < score
                                  ? color
                                  : colors.outline.withValues(alpha: 0.4),
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                      Text(
                        label,
                        semanticsLabel: 'Password strength: $label',
                        style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

/// "I have a referral code": ticking the box opens the code field.
class ReferralField extends StatelessWidget {
  const ReferralField({
    super.key,
    required this.controller,
    required this.isOpen,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool isOpen;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          value: isOpen,
          onChanged: (value) => onChanged(value ?? false),
          title: const Text(
            'I have a referral code',
            style: TextStyle(fontSize: 15),
          ),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          horizontalTitleGap: 4,
          dense: true,
          activeColor: colors.primary,
          checkColor: colors.onPrimary,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: !isOpen
              ? const SizedBox(width: double.infinity)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: controller,
                      autofocus: true,
                      validator: Validators.referralCode,
                      textCapitalization: TextCapitalization.characters,
                      autocorrect: false,
                      enableSuggestions: false,
                      inputFormatters: const [ReferralCodeFormatter()],
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                      decoration: authFieldDecoration(
                        context,
                        label: 'Referral Code',
                        hint: '8-character referral code',
                        icon: Icons.card_giftcard_rounded,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _RewardNote(),
                  ],
                ),
        ),
      ],
    );
  }
}

class _RewardNote extends StatelessWidget {
  const _RewardNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: AppGradients.highlight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.card_giftcard_rounded, color: AppColors.navy),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'You and your friend each get 200 TQ Coins when you join.',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Error from the server, shown above the main button.
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}

/// "New to TripQuickly? Create Account" line under a form.
class AuthSwitch extends StatelessWidget {
  const AuthSwitch({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  final String question;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 15,
          ),
        ),
        TextButton(onPressed: onPressed, child: Text(action)),
      ],
    );
  }
}
