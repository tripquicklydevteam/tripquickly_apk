import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/models/account.dart';

/// The customer's photo, or their initials until they add one.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar(this.profile, {super.key, required this.radius});

  final UserProfile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initials = profile.initials;
    final photo = profile.photo;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      foregroundColor: AppColors.navy,
      foregroundImage: photo == null ? null : MemoryImage(photo),
      child: initials.isEmpty
          ? Icon(Icons.person_rounded, size: radius * 1.2)
          : Text(
              initials,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: radius * (initials.length > 1 ? 0.76 : 0.85),
                fontWeight: FontWeight.w900,
              ),
            ),
    );
  }
}
