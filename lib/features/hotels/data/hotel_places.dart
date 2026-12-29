import 'package:tripquickly/shared/models/listing.dart';

/// The destinations in the Hotels section, in the order they are shown.
const hotelPlaces = [
  Destination(
    name: 'Goa',
    region: 'India',
    image: 'assets/images/samples/goa_huts.jpg',
    about: 'Beach resorts and hotels in North and South Goa.',
  ),
  Destination(
    name: 'Dubai',
    region: 'UAE',
    image: 'assets/images/samples/dubai_marina.jpg',
    about: 'From city budget hotels to marina towers.',
    isInternational: true,
  ),
  Destination(
    name: 'Singapore',
    region: 'Singapore',
    image: 'assets/images/samples/singapore_night.jpg',
    about: 'Central hotels close to the MRT.',
    isInternational: true,
  ),
  Destination(
    name: 'Bali',
    region: 'Indonesia',
    image: 'assets/images/places/bali.jpg',
    about: 'Pool resorts in Seminyak, Ubud and Kuta.',
    isInternational: true,
  ),
  Destination(
    name: 'Kashmir',
    region: 'India',
    image: 'assets/images/places/kashmir.jpg',
    about: 'Hotels by Dal Lake, in Gulmarg and Pahalgam.',
  ),
  Destination(
    name: 'Darjeeling',
    region: 'India',
    image: 'assets/images/places/mirik.jpg',
    about: 'Hill hotels near Mall Road and Mirik Lake.',
  ),
];
