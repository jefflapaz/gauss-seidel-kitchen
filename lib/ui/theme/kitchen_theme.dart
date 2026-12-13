/// Visual theme tokens and typography for Gauss-Seidel Kitchen.
library;

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class KitchenColors {
  const KitchenColors._();

  static const Color warmCream = Color(0xFFFAF6F0);
  static const Color flourWhite = Color(0xFFFFFFFF);
  static const Color parchmentTint = Color(0xFFF5EFE6);
  static const Color warmBorder = Color(0xFFE6DDD0);

  static const Color terracotta = Color(0xFFD95D39);
  static const Color terracottaSoft = Color(0xFFFCEEE9);

  static const Color sageGreen = Color(0xFF588157);
  static const Color sageSoft = Color(0xFFEEF4EE);

  static const Color honeyMustard = Color(0xFFE09F3E);
  static const Color honeySoft = Color(0xFFFDF5E6);

  static const Color chiliRed = Color(0xFFC1292E);
  static const Color chiliSoft = Color(0xFFFDECEC);

  static const Color espresso = Color(0xFF2B2118);
  static const Color roastedCocoa = Color(0xFF6B5B4E);
}

class KitchenTheme {
  const KitchenTheme._();

  static ThemeData buildTheme() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: KitchenColors.espresso,
      displayColor: KitchenColors.espresso,
    );

    final colorScheme = ColorScheme.fromSeed(
      seedColor: KitchenColors.terracotta,
      brightness: Brightness.light,
      primary: KitchenColors.terracotta,
      onPrimary: Colors.white,
      secondary: KitchenColors.sageGreen,
      onSecondary: Colors.white,
      surface: KitchenColors.flourWhite,
      onSurface: KitchenColors.espresso,
      error: KitchenColors.chiliRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: KitchenColors.warmCream,
      textTheme: baseTextTheme,
      cardTheme: CardThemeData(
        color: KitchenColors.flourWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: KitchenColors.warmBorder, width: 1.2),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KitchenColors.warmCream.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: KitchenColors.warmBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: KitchenColors.warmBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: KitchenColors.terracotta, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: KitchenColors.chiliRed, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KitchenColors.terracotta,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: KitchenColors.espresso,
          side: const BorderSide(color: KitchenColors.warmBorder, width: 1.3),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  static TextStyle displayTitle({double size = 30, Color? color}) {
    return GoogleFonts.fraunces(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color ?? KitchenColors.espresso,
      letterSpacing: -0.4,
    );
  }

  static TextStyle sectionTitle({double size = 20, Color? color}) {
    return GoogleFonts.fraunces(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color ?? KitchenColors.espresso,
    );
  }

  static TextStyle labelStyle({
    double size = 13,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color ?? KitchenColors.roastedCocoa,
    );
  }

  static TextStyle monoStyle({
    double size = 13.5,
    FontWeight weight = FontWeight.w500,
    Color? color,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color ?? KitchenColors.espresso,
    );
  }

  /// Formats floating-point numbers cleanly for tables and cards, switching to
  /// scientific notation when values explode during divergence.
  static String formatNumber(double value, {int decimals = 6}) {
    if (value.isNaN) return 'NaN';
    if (value.isInfinite) return value.isNegative ? '-∞' : '+∞';
    final absVal = value.abs();
    if (absVal >= 1e7 || (absVal > 0 && absVal < 1e-6)) {
      return value.toStringAsExponential(4);
    }
    return value.toStringAsFixed(decimals);
  }
}
