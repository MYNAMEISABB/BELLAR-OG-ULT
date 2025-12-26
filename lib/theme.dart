import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  static const EdgeInsets paddingXs = EdgeInsets.all(xs);
  static const EdgeInsets paddingSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingMd = EdgeInsets.all(md);
  static const EdgeInsets paddingLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingXl = EdgeInsets.all(xl);

  static const EdgeInsets horizontalXs = EdgeInsets.symmetric(horizontal: xs);
  static const EdgeInsets horizontalSm = EdgeInsets.symmetric(horizontal: sm);
  static const EdgeInsets horizontalMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets horizontalLg = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets horizontalXl = EdgeInsets.symmetric(horizontal: xl);

  static const EdgeInsets verticalXs = EdgeInsets.symmetric(vertical: xs);
  static const EdgeInsets verticalSm = EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets verticalMd = EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets verticalLg = EdgeInsets.symmetric(vertical: lg);
  static const EdgeInsets verticalXl = EdgeInsets.symmetric(vertical: xl);
}

class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double huge = 40.0;
}

extension TextStyleContext on BuildContext {
  TextTheme get textStyles => Theme.of(this).textTheme;
}

extension TextStyleExtensions on TextStyle {
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);
  TextStyle get extraBold => copyWith(fontWeight: FontWeight.w800);
  TextStyle get black => copyWith(fontWeight: FontWeight.w900);
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get normal => copyWith(fontWeight: FontWeight.w400);
  TextStyle get light => copyWith(fontWeight: FontWeight.w300);
  TextStyle withColor(Color color) => copyWith(color: color);
  TextStyle withSize(double size) => copyWith(fontSize: size);
  TextStyle get uppercase => copyWith(letterSpacing: 1.2);
}

// Bento Dashboard Colors
class BentoColors {
  // Base colors
  static const deepCharcoal = Color(0xFF1C1C1E);
  static const cardSurface = Color(0xFF2C2C2E);
  static const textWhite = Color(0xFFFFFFFF);
  static const textGrey = Color(0xFF8E8E93);
  
  // Accent colors
  static const acidLime = Color(0xFFDFFF00);
  static const salmon = Color(0xFFFF8B7B);
  static const periwinkle = Color(0xFF7C71FF);
  static const skyBlue = Color(0xFF6B9BFF);
  static const pastelYellow = Color(0xFFFFE588);
  
  // Additional colors
  static const errorRed = Color(0xFFFF453A);
  static const successGreen = Color(0xFF30D158);
}

ThemeData get lightTheme => darkTheme;

ThemeData get darkTheme => ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.dark(
    primary: BentoColors.acidLime,
    onPrimary: Colors.black,
    secondary: BentoColors.salmon,
    onSecondary: Colors.black,
    tertiary: BentoColors.periwinkle,
    onTertiary: Colors.white,
    surface: BentoColors.cardSurface,
    onSurface: BentoColors.textWhite,
    error: BentoColors.errorRed,
    onError: Colors.white,
  ),
  brightness: Brightness.dark,
  scaffoldBackgroundColor: BentoColors.deepCharcoal,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: BentoColors.textWhite,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  textTheme: _buildTextTheme(),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: BentoColors.acidLime,
      foregroundColor: Colors.black,
      shape: const StadiumBorder(),
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
    ),
  ),
  iconTheme: const IconThemeData(
    color: BentoColors.textGrey,
  ),
);

TextTheme _buildTextTheme() => TextTheme(
  displayLarge: GoogleFonts.inter(
    fontSize: 57,
    fontWeight: FontWeight.w900,
    color: BentoColors.textWhite,
    letterSpacing: -0.5,
  ),
  displayMedium: GoogleFonts.inter(
    fontSize: 45,
    fontWeight: FontWeight.w900,
    color: BentoColors.textWhite,
  ),
  displaySmall: GoogleFonts.inter(
    fontSize: 36,
    fontWeight: FontWeight.w900,
    color: BentoColors.textWhite,
  ),
  headlineLarge: GoogleFonts.inter(
    fontSize: 32,
    fontWeight: FontWeight.w900,
    color: BentoColors.textWhite,
    letterSpacing: -0.5,
  ),
  headlineMedium: GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: BentoColors.textWhite,
  ),
  headlineSmall: GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: BentoColors.textWhite,
  ),
  titleLarge: GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: BentoColors.textWhite,
  ),
  titleMedium: GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: BentoColors.textWhite,
  ),
  titleSmall: GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: BentoColors.textWhite,
  ),
  labelLarge: GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: BentoColors.textWhite,
    letterSpacing: 0.5,
  ),
  labelMedium: GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: BentoColors.textGrey,
    letterSpacing: 0.5,
  ),
  labelSmall: GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: BentoColors.textGrey,
    letterSpacing: 0.5,
  ),
  bodyLarge: GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: BentoColors.textWhite,
  ),
  bodyMedium: GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: BentoColors.textWhite,
  ),
  bodySmall: GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: BentoColors.textGrey,
  ),
);
