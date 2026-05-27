import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/main_wrapper.dart';

void main() {
  runApp(const ChiliVisionApp());
}

/// Root widget for the ChiliVision application.
///
/// Configures the global [MaterialApp] with:
/// - The custom [AppTheme] (Inter font, green accent, high-contrast palette)
/// - [MainWrapper] as the home screen (bottom navigation shell)
class ChiliVisionApp extends StatelessWidget {
  const ChiliVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChiliVision',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainWrapper(),
    );
  }
}
