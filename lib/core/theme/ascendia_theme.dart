import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ASCENDIA THEME
/// Respect strict des principes non-négociables :
/// - Vert profond #0B241A
/// - Or foncé mat #B89A3C
/// - Border radius 12px constant
/// - Max 2 tailles de titres par écran
/// - Pas d'animations non fonctionnelles

class AscendiaTheme {
  // ============================================
  // COULEURS OFFICIELLES
  // ============================================
  
  static const Color primaryGreen = Color(0xFF0B241A);
  static const Color accentGold = Color(0xFFB89A3C);
  
  static const Color background = Color(0xFFFAFAFA); // AJOUTÉ
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textGrey = Color(0xFF6B6B6B);
  static const Color textLight = Color(0xFFFFFFFF);
  
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorSubtle = Color(0xFF8B5CF6); // Pas de rouge agressif
  
  static const Color divider = Color(0xFFE5E5E5);

  
  // ============================================
  // BORDER RADIUS CONSTANT
  // ============================================
  
  static const double borderRadiusStandard = 12.0;
  static final BorderRadius radiusStandard = BorderRadius.circular(borderRadiusStandard);
  
  // ============================================
  // SPACING
  // ============================================
  
  static const double spacingXS = 8.0;
  static const double spacingS = 16.0;
  static const double spacingM = 24.0;
  static const double spacingL = 32.0;
  static const double spacingXL = 48.0;
  
  // ============================================
  // TYPOGRAPHY
  // ============================================
  
  static TextTheme get textTheme {
    final baseTextTheme = GoogleFonts.interTextTheme();
    
    return baseTextTheme.copyWith(
      // H1 : Titres principaux (24px)
      displayLarge: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textDark,
        letterSpacing: -0.5,
      ),
      
      // H2 : Sous-titres (18px)
      displayMedium: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textDark,
        letterSpacing: -0.3,
      ),
      
      // Body : Texte normal (16px)
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textDark,
        height: 1.5,
      ),
      
      // Body Small : Texte secondaire (14px)
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textGrey,
        height: 1.4,
      ),
      
      // Caption : Texte très petit (12px)
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textGrey,
      ),
      
      // Button : Texte des boutons
      labelLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }
  
  // ============================================
  // THEME DATA
  // ============================================
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      
      colorScheme: ColorScheme.light(
        primary: primaryGreen,
        secondary: accentGold,
        background: backgroundLight,
        surface: backgroundWhite,
        error: errorSubtle,
        onPrimary: textLight,
        onSecondary: textDark,
        onBackground: textDark,
        onSurface: textDark,
      ),
      
      scaffoldBackgroundColor: backgroundLight,
      
      textTheme: textTheme,
      
      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundWhite,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        iconTheme: const IconThemeData(color: textDark),
      ),
      
      // Boutons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: textLight,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: radiusStandard,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGreen,
          side: const BorderSide(color: primaryGreen, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: radiusStandard,
          ),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryGreen,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
      
      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: backgroundWhite,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: radiusStandard,
          borderSide: const BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radiusStandard,
          borderSide: const BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radiusStandard,
          borderSide: const BorderSide(color: primaryGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radiusStandard,
          borderSide: const BorderSide(color: errorSubtle),
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          color: textGrey,
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: textGrey,
        ),
      ),
      
      // Cards
      cardTheme: CardTheme(
        elevation: 0,
        color: backgroundWhite,
        shape: RoundedRectangleBorder(
          borderRadius: radiusStandard,
          side: const BorderSide(color: divider, width: 1),
        ),
        margin: const EdgeInsets.all(0),
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 1,
        space: 24,
      ),
    );
  }
}

/// ANIMATION DURATION (subtile, <300ms)
class AscendiaAnimations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 250);
  
  // Interdiction : animations >500ms sans raison
  static const Duration max = Duration(milliseconds: 300);
}