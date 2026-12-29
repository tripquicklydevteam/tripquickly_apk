import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/models/country.dart';

/// The flag of [country], from the emoji of the phone.
class CountryFlag extends StatelessWidget {
  const CountryFlag(this.country, {super.key, this.size = 22});

  final Country country;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      country.flag,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: size,
        height: 1.2,
        letterSpacing: 0,
        fontFamilyFallback: const ['Noto Color Emoji', 'Apple Color Emoji'],
      ),
    ),
  );
}

/// Asks for a country, by name or by calling code.
Future<Country?> pickCountry(BuildContext context, Country selected) =>
    showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CountryPicker(selected),
    );

class _CountryPicker extends StatefulWidget {
  const _CountryPicker(this.selected);

  final Country selected;

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
  String _text = '';

  /// These come before countries with [text] further on in the name.
  static bool _starts(Country country, String text) =>
      country.name.toLowerCase().startsWith(text) ||
      country.dialCode.startsWith(text) ||
      country.code.startsWith(text);

  @override
  Widget build(BuildContext context) {
    final text = _text.trim().toLowerCase();
    // Headings and countries.
    final rows = text.isEmpty
        ? <Object>[
            'Popular',
            ...Country.popular,
            'All countries',
            ...Country.all,
          ]
        : <Object>[
            ...Country.all.where((country) => _starts(country, text)),
            ...Country.all.where(
              (country) =>
                  !_starts(country, text) &&
                  country.name.toLowerCase().contains(text),
            ),
          ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                onChanged: (text) => setState(() => _text = text),
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Choose your country',
                  hintText: 'Country name or code',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: rows.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No country with this name or code.'),
                    )
                  : ListView.builder(
                      // Starts at the top again for each search.
                      key: ValueKey(text),
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom + 12,
                      ),
                      itemCount: rows.length,
                      itemBuilder: (context, index) => switch (rows[index]) {
                        final Country country => _row(context, country),
                        final heading => _heading(context, '$heading'),
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  );

  Widget _row(BuildContext context, Country country) {
    final isSelected = country == widget.selected;
    return ListTile(
      leading: CountryFlag(country, size: 26),
      title: Text(
        country.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      selected: isSelected,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text(country.dialCode, style: const TextStyle(fontSize: 15)),
          if (isSelected) const Icon(Icons.check_rounded),
        ],
      ),
      onTap: () => Navigator.of(context).pop(country),
    );
  }
}
