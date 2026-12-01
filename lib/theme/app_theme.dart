import 'package:flutter/material.dart';

/// Branding for the restaurant the app is based on.
/// Change these values to re-theme the app for a different place.
class AppBrand {
  AppBrand._();

  static const String restaurantName = "Osmow's";
  static const String appName = "Osmow's Order Planner";
  static const String tagline = 'Shawarma on the rocks, planned your way.';

  static const Color red = Color(0xFFC8102E);
  static const Color charcoal = Color(0xFF1E1E1E);
  static const Color gold = Color(0xFFF2A900);
  static const Color goldTranslucent = Color(0x99F2A900);
  static const Color cream = Color(0xFFFFF8F0);
}

/// Builds the Material 3 theme from the brand colours.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppBrand.red,
      primary: AppBrand.red,
      secondary: AppBrand.gold,
      surface: AppBrand.cream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppBrand.cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppBrand.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 2,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppBrand.gold,
        foregroundColor: AppBrand.charcoal,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        indicatorColor: AppBrand.goldTranslucent,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
