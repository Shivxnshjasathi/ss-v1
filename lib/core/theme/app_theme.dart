import 'package:flutter/material.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';

class AppTheme {
  // Exact Figma Sampatti Bazar Palette
  static const Color primaryOrange = Color(0xFFF86A16);
  static const Color primaryOrangeLight = Color(0xFFF97D33);
  static const Color softPeach = Color(0xFFFEECE0);
  static const Color peachGlow = Color(0xFFFFEDE1);
  static const Color navyDark = Color(0xFF162B3D);
  static const Color verifiedGreen = Color(0xFF16A34A);
  static const Color verifiedGreenBg = Color(0xFFE8F8EE);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color borderLight = Color(0xFFF0EAE5);

  // Kept as aliases for backward compatibility across existing screens
  static const Color primaryBlue = primaryOrange;
  static const Color primaryGradientStart = primaryOrange;
  static const Color primaryGradientEnd = primaryOrangeLight;
  static const Color cyanAccent = primaryOrangeLight;

  static const Color surfaceLight = Color(0xFFFFFAF7);
  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color cardDark = Color(0xFF1E293B);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: surfaceLight,
      cardColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryOrange,
        primary: primaryOrange,
        secondary: navyDark,
        surface: Colors.white,
      ),
      textTheme: TextTheme(
        displayLarge: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w800,
          color: textPrimary,
          letterSpacing: -1.0,
        ),
        displayMedium: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.8,
        ),
        displaySmall: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        headlineLarge: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        headlineMedium: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        headlineSmall: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: textPrimary,
          fontSize: 18.sp,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          color: textPrimary,
          fontSize: 16.sp,
        ),
        titleSmall: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          color: textPrimary,
          fontSize: 14.sp,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Poppins',
          color: textPrimary,
          fontSize: 15.sp,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Poppins',
          color: textPrimary,
          fontSize: 14.sp,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Poppins',
          color: textSecondary,
          fontSize: 12.sp,
          height: 1.4,
        ),
        labelLarge: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: textPrimary, size: 22),
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          color: textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 18.sp,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.w),
          side: const BorderSide(color: borderLight),
        ),
        color: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: TextStyle(
          fontFamily: 'Poppins',
          color: textSecondary.withValues(alpha: 0.7),
          fontSize: 13.sp,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.w),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.w),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.w),
          borderSide: const BorderSide(color: primaryOrange, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.w),
          ),
          padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 24.w),
          textStyle: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 15.sp,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          backgroundColor: Colors.white,
          side: const BorderSide(color: borderLight, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.w),
          ),
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
          textStyle: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryOrange;
          return const Color(0xFFE2E8F0);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryOrange,
        inactiveTrackColor: softPeach,
        thumbColor: primaryOrange,
        overlayColor: primaryOrange.withValues(alpha: 0.15),
        valueIndicatorColor: primaryOrange,
        valueIndicatorTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
      dividerColor: borderLight,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      brightness: Brightness.dark,
      scaffoldBackgroundColor: surfaceDark,
      cardColor: cardDark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryOrange,
        brightness: Brightness.dark,
        primary: primaryOrange,
        secondary: primaryOrangeLight,
        surface: cardDark,
      ),
      textTheme: TextTheme(
        displayLarge: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: -1.0,
        ),
        displayMedium: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        displaySmall: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        headlineLarge: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        headlineMedium: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        headlineSmall: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: Colors.white,
          fontSize: 18.sp,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          color: Colors.white,
          fontSize: 16.sp,
        ),
        titleSmall: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          color: Colors.white,
          fontSize: 14.sp,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontSize: 15.sp,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white70,
          fontSize: 14.sp,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white54,
          fontSize: 12.sp,
          height: 1.4,
        ),
        labelLarge: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white, size: 22),
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 18.sp,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.w),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        color: cardDark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.w),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.w),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.w),
          borderSide: const BorderSide(color: primaryOrange, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.w),
          ),
          padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 24.w),
          textStyle: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 15.sp,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryOrange;
          return Colors.white24;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dividerColor: Colors.white.withValues(alpha: 0.1),
    );
  }
}

extension ThemeExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  bool get isDarkMode => theme.brightness == Brightness.dark;

  Color get surfaceColor => colorScheme.surface;
  Color get scaffoldColor => theme.scaffoldBackgroundColor;
  Color get primaryTextColor =>
      theme.brightness == Brightness.dark ? Colors.white : AppTheme.textPrimary;
  Color get secondaryTextColor => theme.brightness == Brightness.dark
      ? const Color(0xFF94A3B8)
      : AppTheme.textSecondary;
  Color get borderColor => isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : AppTheme.borderLight;
  Color get cardColor => theme.cardColor;
  Color get iconColor => theme.iconTheme.color ?? AppTheme.textPrimary;
}
