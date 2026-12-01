import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Entry point: launches the Osmow's Order Planner app.
void main() {
  runApp(const OsmowsOrderPlannerApp());
}

/// Root widget that applies the restaurant theme and opens the home screen.
class OsmowsOrderPlannerApp extends StatelessWidget {
  const OsmowsOrderPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppBrand.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
