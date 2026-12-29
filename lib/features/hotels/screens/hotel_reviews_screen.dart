import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/hotels/widgets/hotel_sections.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';

/// Every review of a hotel from the API.
class HotelReviewsScreen extends StatelessWidget {
  const HotelReviewsScreen({
    super.key,
    required this.stay,
    required this.details,
  });

  final Stay stay;
  final HotelDetails details;

  @override
  Widget build(BuildContext context) =>
      AppPage(title: 'Guest Reviews', children: [GuestReviews(stay, details)]);
}
