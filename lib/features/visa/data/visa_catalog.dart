import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/models/listing.dart';

/// Help with one kind of visa or entry form.
class VisaService {
  const VisaService({
    required this.name,
    required this.stay,
    required this.processing,
    required this.price,
    required this.kinds,
  });

  final String name;
  final String stay;
  final String processing;
  final Set<VisaKind> kinds;

  /// Per person.
  final int price;
}

class VisaCountry {
  const VisaCountry({
    required this.place,
    required this.visaType,
    required this.maxStay,
    required this.services,
    required this.documents,
  });

  final Destination place;
  final String visaType;
  final String maxStay;
  final List<VisaService> services;
  final List<String> documents;

  int get lowestPrice =>
      services.map((service) => service.price).reduce((a, b) => a < b ? a : b);
}

/// The categories of visas. A service can be in more than one.
enum VisaKind {
  tourist('Tourist Visa', Icons.luggage_rounded),
  online('Online Visa', Icons.laptop_mac_rounded),
  arrival('Visa on Arrival', Icons.flight_land_rounded),
  card('Arrival Card', Icons.badge_rounded),
  fast('Fast Service', Icons.bolt_rounded);

  const VisaKind(this.label, this.icon);

  final String label;
  final IconData icon;

  bool contains(VisaService service) => service.kinds.contains(this);

  /// Only the countries that have it, with their services of this kind.
  List<(VisaCountry, List<VisaService>)> get services => [
    for (final country in visaCountries)
      if (country.services.where(contains).toList() case final found
          when found.isNotEmpty)
        (country, found),
  ];
}

VisaCountry visaCountry(Destination place) =>
    visaCountries.firstWhere((country) => country.place.name == place.name);

/// Sample prices and times, not embassy information.
///
/// TODO(backend): replace with checked details before release.
const visaCountries = [
  VisaCountry(
    place: Destination(
      name: 'Dubai',
      region: 'UAE',
      image: 'assets/images/samples/dubai.jpg',
      about: 'Online tourist visas for the United Arab Emirates.',
      isInternational: true,
    ),
    visaType: 'Tourist eVisa',
    maxStay: '60 days',
    services: [
      VisaService(
        name: '30-day tourist visa',
        stay: 'Up to 30 days',
        processing: '3 to 5 working days',
        price: 7200,
        kinds: {VisaKind.tourist, VisaKind.online},
      ),
      VisaService(
        name: '60-day tourist visa',
        stay: 'Up to 60 days',
        processing: '4 to 6 working days',
        price: 12500,
        kinds: {VisaKind.tourist, VisaKind.online},
      ),
    ],
    documents: [
      'Passport valid for 6 months after your trip',
      'Passport-size photo with a white background',
      'Return flight tickets',
      'Hotel booking or address of your host',
    ],
  ),
  VisaCountry(
    place: Destination(
      name: 'Singapore',
      region: 'Singapore',
      image: 'assets/images/samples/singapore.jpg',
      about: 'Tourist visas for holidays and family visits.',
      isInternational: true,
    ),
    visaType: 'Tourist visa',
    maxStay: '30 days',
    services: [
      VisaService(
        name: 'Tourist visa',
        stay: 'Up to 30 days',
        processing: '4 to 6 working days',
        price: 3400,
        kinds: {VisaKind.tourist},
      ),
      VisaService(
        name: 'Tourist visa, faster service',
        stay: 'Up to 30 days',
        processing: '3 working days',
        price: 5200,
        kinds: {VisaKind.tourist, VisaKind.fast},
      ),
    ],
    documents: [
      'Passport valid for 6 months after your trip',
      'Filled and signed visa form',
      'Recent passport-size photo',
      'Cover letter with your travel plan',
      'Bank statements for the last 3 months',
    ],
  ),
  VisaCountry(
    place: Destination(
      name: 'Bali',
      region: 'Indonesia',
      image: 'assets/images/samples/bali.jpg',
      about: 'Visa on arrival, or online before you fly to Indonesia.',
      isInternational: true,
    ),
    visaType: 'Visa on arrival',
    maxStay: '30 days',
    services: [
      VisaService(
        name: 'Online visa before you fly',
        stay: 'Up to 30 days',
        processing: '2 to 4 working days',
        price: 4200,
        kinds: {VisaKind.tourist, VisaKind.online},
      ),
      VisaService(
        name: 'Help with visa on arrival',
        stay: 'Up to 30 days',
        processing: 'At the airport',
        price: 3900,
        kinds: {VisaKind.arrival},
      ),
    ],
    documents: [
      'Passport valid for 6 months from arrival',
      'Return or onward flight ticket',
      'Address of your hotel in Bali',
      'Customs form, filled in online',
    ],
  ),
  VisaCountry(
    place: Destination(
      name: 'Malaysia',
      region: 'Malaysia',
      image: 'assets/images/places/malaysia.jpg',
      about: 'Help with entry forms and tourist visas for Malaysia.',
      isInternational: true,
    ),
    visaType: 'Entry form or eVisa',
    maxStay: '30 days',
    services: [
      VisaService(
        name: 'Digital arrival card',
        stay: 'With your entry permission',
        processing: '1 working day',
        price: 500,
        kinds: {VisaKind.card, VisaKind.fast},
      ),
      VisaService(
        name: 'Tourist eVisa',
        stay: 'Up to 30 days',
        processing: '3 to 5 working days',
        price: 3800,
        kinds: {VisaKind.tourist, VisaKind.online},
      ),
    ],
    documents: [
      'Passport valid for 6 months from arrival',
      'Return flight tickets',
      'Hotel booking',
      'Proof of money for your stay',
    ],
  ),
];
