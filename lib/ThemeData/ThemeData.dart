import 'package:flutter/material.dart';
import 'colors.dart'; // Import your color palette

final ThemeData appTheme = ThemeData(
  colorScheme: ColorScheme(
    primary: AppColors.primary,
    primaryContainer: AppColors.primaryVariant,
    secondary: AppColors.secondary,
    secondaryContainer: AppColors.secondary.withOpacity(0.7),
    background: AppColors.background,
    surface: AppColors.surface,
    error: AppColors.error,
    onPrimary: Colors.white,
    onSecondary: Colors.black,
    onSurface: Colors.black,
    onBackground: Colors.black,
    onError: Colors.white,
    brightness: Brightness.light, // Change to Brightness.dark for dark mode
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: AppColors.textPrimary),
    bodyMedium: TextStyle(color: AppColors.textSecondary),
  ),
  visualDensity: VisualDensity.adaptivePlatformDensity,
);
