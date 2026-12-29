import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/utils/validators.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

const genders = ['Male', 'Female', 'Other'];

String travellerDetails(Traveller traveller) =>
    '${plural(traveller.age, 'year')}, ${traveller.gender}'
    '${traveller.isChild ? ' (child)' : ''}';

/// Adds or edits a traveller, and returns the saved one.
class TravellerFormScreen extends StatefulWidget {
  const TravellerFormScreen({super.key, this.traveller});

  final Traveller? traveller;

  @override
  State<TravellerFormScreen> createState() => _TravellerFormScreenState();
}

class _TravellerFormScreenState extends State<TravellerFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.traveller?.name);
  late final _age = TextEditingController(
    text: widget.traveller?.age.toString(),
  );
  late String? _gender = widget.traveller?.gender;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  static String? _checkAge(String? value) {
    final age = int.tryParse(value ?? '');
    return age == null || age < 2 || age > 110
        ? 'Please enter an age from 2 to 110.'
        : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final traveller = Traveller(
      id: widget.traveller?.id ?? session.newId(),
      name: _name.text.trim(),
      age: int.parse(_age.text),
      gender: _gender!,
    );
    session.saveTraveller(traveller);
    Navigator.of(context).pop(traveller);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: widget.traveller == null ? 'Add Traveller' : 'Edit Traveller',
    bottom: SlideButton(label: 'Save Traveller', onSubmitted: _save),
    children: [
      Form(
        key: _form,
        child: Column(
          spacing: 16,
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name, as on ID',
              ),
              validator: Validators.name,
            ),
            TextFormField(
              controller: _age,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Age'),
              validator: _checkAge,
            ),
            DropdownButtonFormField<String>(
              initialValue: _gender,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: [
                for (final gender in genders)
                  DropdownMenuItem(value: gender, child: Text(gender)),
              ],
              onChanged: (gender) => _gender = gender,
              validator: (gender) =>
                  gender == null ? 'Please select a gender.' : null,
            ),
          ],
        ),
      ),
    ],
  );
}
