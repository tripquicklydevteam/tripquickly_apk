import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/core/theme/theme_controller.dart';
import 'package:tripquickly/features/splash/splash_screen.dart';

void main() {
  runApp(const TripQuicklyApp());
}

class TripQuicklyApp extends StatelessWidget {
  const TripQuicklyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'TripQuickly',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        // Keeps the status bar icons readable on screens without an AppBar.
        builder: (context, child) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final style = isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: style.copyWith(statusBarColor: Colors.transparent),
            child: child!,
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
