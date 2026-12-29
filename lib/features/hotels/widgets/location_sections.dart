import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/utils/contact_launcher.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// The full address, which can be copied.
class HotelAddress extends StatelessWidget {
  const HotelAddress(this.stay, {super.key});

  final Stay stay;

  @override
  Widget build(BuildContext context) {
    final address = stay.details?.address ?? stay.area;
    final landmark = stay.details?.landmark;
    return ListTile(
      leading: const Icon(Icons.location_on_outlined),
      title: Text(address),
      subtitle: landmark == null ? null : Text(landmark),
      trailing: IconButton(
        tooltip: 'Copy address',
        icon: const Icon(Icons.copy_rounded, size: 20),
        onPressed: () => ContactLauncher.copy(context, address),
      ),
    );
  }
}

/// Every way to reach the hotel.
class HotelContact extends StatelessWidget {
  const HotelContact(this.details, {super.key});

  final HotelDetails details;

  static bool isKnown(HotelDetails? details) =>
      details != null &&
      [
        details.phone,
        details.whatsapp,
        details.email,
        details.website,
      ].any((way) => way != null);

  /// The app dials Indian numbers without the country code.
  static String _local(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (details.phone case final phone?)
          MenuItem(
            icon: Icons.call_outlined,
            title: 'Call the hotel',
            subtitle: phone,
            onTap: () => ContactLauncher.call(context, _local(phone)),
          ),
        if (details.whatsapp case final phone?)
          MenuItem(
            icon: Icons.chat_outlined,
            title: 'WhatsApp',
            subtitle: phone,
            onTap: () => ContactLauncher.whatsApp(context, _local(phone)),
          ),
        if (details.email case final email?)
          MenuItem(
            icon: Icons.mail_outline_rounded,
            title: 'Email',
            subtitle: email,
            onTap: () => ContactLauncher.email(context, email),
          ),
        if (details.website case final website?)
          MenuItem(
            icon: Icons.language_rounded,
            title: 'Website',
            subtitle: website,
            onTap: () => ContactLauncher.website(context, website),
          ),
      ],
    );
  }
}

/// A drawn map with a pin. The real map opens in the map app.
///
/// TODO(maps): show a live map here once there is a map key.
class HotelMap extends StatelessWidget {
  const HotelMap(this.stay, {super.key});

  final Stay stay;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final place = stay.details?.position ?? '${stay.title}, ${stay.area}';
    void open() => ContactLauncher.showOnMap(context, place);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: 'Open the map',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: GestureDetector(
              onTap: open,
              child: SizedBox(
                height: 170,
                child: CustomPaint(
                  painter: _MapPainter(isDark: isDark),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.navy,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          stay.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.location_on_rounded,
                        size: 48,
                        color: isDark ? AppColors.cyan : AppColors.royalBlue,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: _button,
                onPressed: open,
                icon: const Icon(Icons.map_outlined, size: 20),
                label: const _OneLine('View map'),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                style: _button,
                onPressed: () => ContactLauncher.directionsTo(context, place),
                icon: const Icon(Icons.directions_rounded, size: 20),
                label: const _OneLine('Directions'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static const _button = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 48)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
  );
}

class _OneLine extends StatelessWidget {
  const _OneLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text));
}

/// Streets and parks that stand for no real place.
class _MapPainter extends CustomPainter {
  const _MapPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final (width, height) = (size.width, size.height);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = isDark ? AppColors.night : const Color(0xFFE9F1F6),
    );
    final park = Paint()
      ..color = isDark ? const Color(0xFF0F3A45) : const Color(0xFFCFEBD9);
    for (final (x, y, w, h) in const [
      (0.04, 0.08, 0.2, 0.3),
      (0.72, 0.62, 0.24, 0.32),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * width, y * height, w * width, h * height),
          const Radius.circular(10),
        ),
        park,
      );
    }
    final street = Paint()
      ..color = isDark ? AppColors.nightBorder : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    for (final (x1, y1, x2, y2) in const [
      (0.28, 0.0, 0.22, 1.0),
      (0.48, 0.0, 0.44, 1.0),
      (0.68, 0.0, 0.7, 1.0),
      (0.88, 0.0, 0.92, 1.0),
      (0.0, 0.22, 1.0, 0.16),
      (0.0, 0.84, 1.0, 0.9),
    ]) {
      canvas.drawLine(
        Offset(x1 * width, y1 * height),
        Offset(x2 * width, y2 * height),
        street,
      );
    }
    final road = Path()
      ..moveTo(0, height * 0.6)
      ..cubicTo(
        width * 0.3,
        height * 0.45,
        width * 0.6,
        height * 0.85,
        width,
        height * 0.48,
      );
    canvas.drawPath(road, street..strokeWidth = 13);
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.isDark != isDark;
}

/// Places around the hotel with their distance, the closest first.
class NearbyPlaces extends StatelessWidget {
  const NearbyPlaces(this.stay, {super.key});

  final Stay stay;

  static IconData _iconOf(String type) => switch (type.toLowerCase()) {
    'airport' => Icons.flight_rounded,
    'railway station' || 'train station' => Icons.train_rounded,
    'metro station' => Icons.subway_rounded,
    'bus stand' || 'bus station' => Icons.directions_bus_rounded,
    'beach' => Icons.beach_access_rounded,
    'restaurant' => Icons.restaurant_rounded,
    'market' || 'shopping' => Icons.shopping_bag_outlined,
    'hospital' => Icons.local_hospital_outlined,
    'attraction' => Icons.photo_camera_outlined,
    _ => Icons.near_me_outlined,
  };

  /// "Dal Lake 0.3 km"
  static final _withDistance = RegExp(r'^(.*) ([\d.]+ k?m)$');

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (stay.details case final details?)
        for (final place in details.nearby)
          _row(_iconOf(place.type), place.name, place.type, place.distance)
      else
        for (final place in stay.nearby)
          if (_withDistance.firstMatch(place) case final match?)
            _row(_iconOf(''), match[1]!, '', match[2])
          else
            _row(_iconOf(''), place, '', null),
    ],
  );

  Widget _row(IconData icon, String name, String type, String? distance) =>
      ListTile(
        leading: Icon(icon),
        title: Text(name),
        subtitle: type.isEmpty ? null : Text(type),
        trailing: distance == null
            ? null
            : Text(
                distance,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
      );
}
