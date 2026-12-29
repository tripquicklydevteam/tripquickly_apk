import 'package:material_ui/material_ui.dart';

/// Colours taken from the TripQuickly website (`frontend/html/css`).
///
/// Widgets should normally read colours from the theme. Use these directly
/// only for brand artwork. See `docs/design_system.md`.
abstract final class AppColors {
  // Blues
  static const navy = Color(0xFF04356D);
  static const royalBlue = Color(0xFF064E9F);
  static const blue = Color(0xFF0071BA);
  static const teal = Color(0xFF157CA0);
  static const lagoon = Color(0xFF1F8BBB);
  static const cyan = Color(0xFF61D0F7);
  static const sky = Color(0xFF76C4F2);
  static const paleSky = Color(0xFFDFF3FE);
  static const mist = Color(0xFFF5FBFF);

  /// Half as strong as [paleSky]. Takes turns with it and white behind
  /// sections. See `sectionTint`.
  static const paleSkyLight = Color(0xFFEFF9FF);

  // Accents. Gold and amber are only for the last onboarding page.
  static const gold = Color(0xFFF7B500);
  static const amber = Color(0xFFFF8A00);
  static const error = Color(0xFFD93025);

  /// Only for the discount next to a package's price.
  static const sale = Color(0xFFE11D48);
  static const success = Color(0xFF1A7F37);

  /// A payment that is due, and a booking that is paid in part.
  static const due = Color(0xFF9A5200);

  // Neutrals
  static const ink = Color(0xFF222222);
  static const grey = Color(0xFF6F6F6F);
  static const border = Color(0xFFC8C8C8);

  // Dark mode. The website has none, so these are deeper shades of its navy.
  static const night = Color(0xFF061A33);
  static const nightRaised = Color(0xFF0D2A4D);
  static const nightSoft = Color(0xFF0A2240);
  static const nightHigh = Color(0xFF133660);
  static const nightBorder = Color(0xFF3A5A80);
}

/// Gradients taken from the TripQuickly website.
abstract final class AppGradients {
  /// Main buttons, from light to dark blue. The light part is short, so white
  /// text stays readable.
  static const raised = LinearGradient(
    colors: [AppColors.sky, AppColors.blue, AppColors.navy],
    stops: [0, 0.32, 1],
  );

  /// The same for dark mode, ending lighter to stand out from the page.
  static const raisedDark = LinearGradient(
    colors: [AppColors.sky, AppColors.blue, AppColors.royalBlue],
    stops: [0, 0.32, 1],
  );

  /// The onboarding Next button.
  static const button = LinearGradient(
    colors: [AppColors.blue, AppColors.navy],
  );

  /// Page headers.
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.navy, AppColors.blue, AppColors.lagoon],
    stops: [0, 0.7, 1],
  );

  /// Rewards, discounts and highlights. Goes with navy text.
  static const highlight = LinearGradient(
    colors: [AppColors.cyan, AppColors.sky],
  );

  /// Only for the last onboarding page.
  static const gold = LinearGradient(colors: [AppColors.gold, AppColors.amber]);
}
