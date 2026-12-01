import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Round gold badge with a shawarma icon, used as the app's logo.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppBrand.gold,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(Icons.kebab_dining, color: AppBrand.red, size: size * 0.6),
    );
  }
}
