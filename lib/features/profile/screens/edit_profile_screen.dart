import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/utils/photo_picker.dart';
import 'package:tripquickly/features/settings/screens/settings_screen.dart';
import 'package:tripquickly/features/travelers/screens/traveller_form_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/country.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/card_heading.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/pill_button.dart';
import 'package:tripquickly/shared/widgets/profile_avatar.dart';
import 'package:tripquickly/shared/widgets/soft_pill.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  var _form = GlobalKey<FormState>();
  final _old = session.profile;
  late final _firstName = TextEditingController(text: _old.firstName);
  late final _lastName = TextEditingController(text: _old.lastName);
  late final _email = TextEditingController(text: _old.email);
  late String? _gender = _old.gender;
  late DateTime? _birthDate = _old.birthDate;
  late Uint8List? _photo = _old.photo;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    super.dispose();
  }

  static String? _checkEmail(String? value) {
    final text = (value ?? '').trim();
    return text.isEmpty || RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)
        ? null
        : 'Please enter a valid email address.';
  }

  Future<void> _pickBirthDate() async {
    final today = DateTime.now().dateOnly;
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1915),
      lastDate: today,
      initialDate: _birthDate ?? DateTime(today.year - 25),
      helpText: 'Date of birth',
    );
    if (date != null) setState(() => _birthDate = date);
  }

  Future<void> _pickPhoto() async {
    final photo = await PhotoPicker.pick(context);
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    session.saveProfile(
      UserProfile(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        phone: _old.phone,
        email: _email.text.trim(),
        gender: _gender,
        birthDate: _birthDate,
        photo: _photo,
      ),
    );
    context.showMessage('Your profile was saved.');
    Navigator.of(context).pop();
  }

  /// Back to what was saved last.
  void _discard() {
    FocusScope.of(context).unfocus();
    _firstName.text = _old.firstName;
    _lastName.text = _old.lastName;
    _email.text = _old.email;
    setState(() {
      _gender = _old.gender;
      _birthDate = _old.birthDate;
      _photo = _old.photo;
      // Also clears the error messages.
      _form = GlobalKey<FormState>();
    });
    context.showMessage('Your changes were discarded.');
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'My Profile',
    children: [
      _photoCard(),
      const SizedBox(height: 12),
      Panel(
        child: Form(key: _form, child: _details()),
      ),
      const SizedBox(height: 12),
      const Panel(child: _Security()),
    ],
  );

  Widget _photoCard() => TravelBackdrop(
    borderRadius: BorderRadius.circular(18),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: _photo == null ? 'Add photo' : 'Change photo',
            excludeSemantics: true,
            onTap: _pickPhoto,
            child: GestureDetector(
              onTap: _pickPhoto,
              child: Stack(
                children: [
                  // Follows the name as it is typed.
                  ListenableBuilder(
                    listenable: Listenable.merge([_firstName, _lastName]),
                    builder: (context, _) => ProfileAvatar(
                      UserProfile(
                        firstName: _firstName.text.trim(),
                        lastName: _lastName.text.trim(),
                        photo: _photo,
                      ),
                      radius: 40,
                    ),
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.cyan,
                      foregroundColor: AppColors.navy,
                      child: Icon(Icons.photo_camera_rounded, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _old.fullName.isEmpty ? 'Add your name' : _old.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Add or update your personal details.',
                  style: TextStyle(color: Colors.white, height: 1.35),
                ),
                if (_photo != null)
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => setState(() => _photo = null),
                    child: const Text('Remove photo'),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _details() {
    final fields = [
      _Labelled(
        'First Name',
        isRequired: true,
        child: TextFormField(
          controller: _firstName,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: _box(context, hint: 'Your first name'),
          validator: (value) => (value ?? '').trim().isEmpty
              ? 'Please enter your first name.'
              : null,
        ),
      ),
      _Labelled(
        'Last Name',
        child: TextFormField(
          controller: _lastName,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: _box(context, hint: 'Your last name'),
        ),
      ),
      _Labelled('Mobile Number', child: _LoginNumber(_old.phone)),
      _Labelled(
        'Email ID',
        child: TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: _box(context, hint: 'name@example.com'),
          validator: _checkEmail,
        ),
      ),
      _Labelled(
        'Gender',
        child: _GenderChoice(
          selected: _gender,
          onSelect: (gender) => setState(() => _gender = gender),
        ),
      ),
      _Labelled(
        'Date of Birth',
        child: Semantics(
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _pickBirthDate,
            child: InputDecorator(
              isEmpty: _birthDate == null,
              decoration: _box(
                context,
                hint: 'Select your date of birth',
                icon: Icons.calendar_today_outlined,
              ),
              child: _birthDate == null
                  ? null
                  : Text(
                      _birthDate!.readable,
                      style: const TextStyle(fontSize: 16),
                    ),
            ),
          ),
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CardHeading(
          'Personal Details',
          icon: Icons.person_outline_rounded,
          note: 'These details are used on your bookings and invoices.',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 560
              ? Column(spacing: 16, children: fields)
              // Two fields next to each other.
              : Column(
                  spacing: 16,
                  children: [
                    for (var i = 0; i < fields.length; i += 2)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 16,
                        children: [
                          Expanded(child: fields[i]),
                          Expanded(child: fields[i + 1]),
                        ],
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 20),
        Row(
          spacing: 10,
          children: [
            Flexible(
              child: PillButton(
                icon: Icons.check_rounded,
                label: 'Save Changes',
                isMain: true,
                onPressed: _save,
              ),
            ),
            Flexible(
              child: PillButton(
                icon: Icons.undo_rounded,
                label: 'Discard',
                onPressed: _discard,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// White, so that it stands out on the blue shades of the cards.
InputDecoration _box(
  BuildContext context, {
  required String hint,
  IconData? icon,
}) => InputDecoration(
  hintText: hint,
  hintMaxLines: 1,
  filled: true,
  fillColor: Theme.of(context).brightness == Brightness.dark
      ? AppColors.nightSoft
      : Colors.white,
  suffixIcon: icon == null
      ? null
      : Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
);

/// A field with its name above it.
class _Labelled extends StatelessWidget {
  const _Labelled(this.label, {required this.child, this.isRequired = false});

  final String label;
  final Widget child;
  final bool isRequired;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text.rich(
        TextSpan(
          text: label,
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                semanticsLabel: ', required',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 6),
      child,
    ],
  );
}

/// The number used to log in, which stays as it is.
class _LoginNumber extends StatelessWidget {
  const _LoginNumber(this.phone);

  final String phone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: colors.onSurface.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.outline.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      PhoneNumber.display(phone),
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SoftPill(
                      'Verified',
                      AppColors.success,
                      icon: Icons.check_rounded,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Text(
          "Your login number can't be changed.",
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
        ),
      ],
    );
  }
}

class _GenderChoice extends StatelessWidget {
  const _GenderChoice({required this.selected, required this.onSelect});

  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (final gender in genders) Expanded(child: _option(context, gender)),
    ],
  );

  Widget _option(BuildContext context, String gender) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isChosen = gender == selected;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: Material(
        color: theme.brightness == Brightness.dark
            ? AppColors.nightSoft
            : Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isChosen ? colors.primary : colors.outline,
            width: isChosen ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: () => onSelect(gender),
          child: Container(
            height: 54,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 6,
                children: [
                  Icon(
                    isChosen
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: isChosen ? colors.primary : colors.onSurfaceVariant,
                  ),
                  Text(
                    gender,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isChosen ? FontWeight.w900 : FontWeight.w400,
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

/// Logging out everywhere, and deleting the account.
class _Security extends StatelessWidget {
  const _Security();

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 560;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CardHeading(
              'Account Security',
              icon: Icons.verified_user_outlined,
            ),
            const SizedBox(height: 14),
            _row(
              context,
              isWide: isWide,
              title: 'Log out from all devices',
              text:
                  'Log out of your TripQuickly account on every phone, tablet '
                  'and computer, including this one.',
              button: PillButton(
                icon: Icons.devices_rounded,
                label: 'Log out everywhere',
                onPressed: () => askToLogOutEverywhere(context),
              ),
            ),
            const Divider(height: 28),
            _row(
              context,
              isWide: isWide,
              title: 'Delete account',
              titleColor: error,
              text:
                  'Permanently delete your account, trip history and TQ Coin '
                  "balance. This can't be undone.",
              button: PillButton(
                icon: Icons.delete_outline_rounded,
                label: 'Delete my account',
                color: error,
                onPressed: () => askToDeleteAccount(context),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _row(
    BuildContext context, {
    required bool isWide,
    required String title,
    required String text,
    required Widget button,
    Color? titleColor,
  }) {
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: titleColor,
            fontSize: 15.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 13.5,
            height: 1.4,
          ),
        ),
      ],
    );
    if (isWide) {
      return Row(
        spacing: 16,
        children: [
          Expanded(child: about),
          button,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [about, button],
    );
  }
}
