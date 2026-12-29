import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/utils/validators.dart';
import 'package:tripquickly/features/authentication/widgets/auth_fields.dart';
import 'package:tripquickly/features/authentication/widgets/auth_form_state.dart';
import 'package:tripquickly/features/support/data/enquiry_repository.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

/// The website's enquiry form, for custom trips and questions.
class EnquiryScreen extends StatefulWidget {
  const EnquiryScreen({
    super.key,
    this.type = 'Tour',
    this.destination,
    this.about,
    this.from,
    this.trip,
  });

  static const visa = 'Visa';

  /// The kind of enquiry chosen at first.
  final String type;
  final String? destination;

  /// What the question is about, such as a package name.
  final String? about;

  /// The starting city, date and guests, when chosen before.
  final String? from;
  final TripPlan? trip;

  @override
  State<EnquiryScreen> createState() => _EnquiryScreenState();
}

class _EnquiryScreenState extends State<EnquiryScreen>
    with AuthFormState<EnquiryScreen> {
  static const _types = ['Tour', 'Hotel', EnquiryScreen.visa, 'General'];

  late final _name = TextEditingController(text: session.profile.fullName);
  late final _phone = PhoneController.of(session.profile.phone);
  late final _to = TextEditingController(text: widget.destination);
  late final _message = TextEditingController(
    text: widget.about == null
        ? null
        : 'I have a question about '
              '${widget.about}: ',
  );
  late String _type = widget.type;
  late String _from = widget.from ?? Catalog.cities.first;
  late DateTime? _start = widget.trip?.start;
  late int _adults = widget.trip?.adults ?? 2;
  late int _children = widget.trip?.children ?? 0;
  bool _isSent = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _to.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now().dateOnly;
    final date = await showDatePicker(
      context: context,
      firstDate: today,
      lastDate: today.addDays(540),
      initialDate: _start ?? today,
      helpText: 'Travel start date',
    );
    if (date != null) setState(() => _start = date);
  }

  Future<void> _submit() async {
    if (!validate()) return;
    final isSent = await run(
      'Sending...',
      () => enquiryRepository.send(
        Enquiry(
          type: _type,
          name: _name.text.trim(),
          phone: _phone.phone,
          from: _from,
          to: _to.text.trim(),
          start: _start,
          adults: _adults,
          children: _children,
          message: _message.text.trim(),
        ),
      ),
    );
    if (isSent) setState(() => _isSent = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_isSent) {
      return AppPage(
        title: 'Enquiry',
        children: [
          EmptyState(
            icon: Icons.mark_email_read_outlined,
            title: 'Thank you!',
            message:
                'This is a demo, so nothing was sent. Once the app is '
                'connected, our travel expert will call you back.',
            action: 'Done',
            onAction: () => Navigator.of(context).pop(),
          ),
        ],
      );
    }
    final isGeneral = _type == 'General';
    return AppPage(
      title: 'Send an Enquiry',
      bottom: SlideButton(
        label: 'Submit',
        busyLabel: busyLabel,
        onSubmitted: _submit,
      ),
      children: [
        Form(
          key: formKey,
          autovalidateMode: autovalidate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'What is your enquiry about?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final type in _types)
                    ChoiceChip(
                      label: Text(type),
                      selected: _type == type,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              NameField(controller: _name),
              PhoneField(controller: _phone),
              if (!isGeneral) ...[
                DropdownButtonFormField<String>(
                  initialValue: _from,
                  decoration: const InputDecoration(labelText: 'Starting city'),
                  items: [
                    for (final city in Catalog.cities)
                      DropdownMenuItem(value: city, child: Text(city)),
                  ],
                  onChanged: (city) => _from = city ?? _from,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _to,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Where do you want to go?',
                  ),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Please enter a place.'
                      : null,
                ),
                const SizedBox(height: 16),
                PickerField(
                  label: 'Travel start date',
                  value: _start?.readable,
                  hint: 'Select date (optional)',
                  icon: Icons.calendar_month_rounded,
                  onTap: _pickDate,
                ),
                const SizedBox(height: 16),
                Panel(
                  child: Column(
                    children: [
                      CountStepper(
                        label: 'Adults',
                        hint: '12 years and above',
                        value: _adults,
                        min: 1,
                        max: 50,
                        onChanged: (count) => setState(() => _adults = count),
                      ),
                      CountStepper(
                        label: 'Children',
                        hint: '2 to 11 years',
                        value: _children,
                        onChanged: (count) => setState(() => _children = count),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _message,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Your question',
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    isGeneral && Validators.name(value) != null
                    ? 'Please write your question.'
                    : null,
              ),
              const SizedBox(height: 12),
              FormError(error),
            ],
          ),
        ),
      ],
    );
  }
}
