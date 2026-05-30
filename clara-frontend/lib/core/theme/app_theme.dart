import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ClaraAI brand color system
class ClaraColors {
  // Brand primaries
  static const Color navy = Color(0xFF1B2B6B);       // deep navy (logo)
  static const Color teal = Color(0xFF4ECDC4);        // teal/mint (logo accent)
  static const Color tealLight = Color(0xFF7EDDD6);
  static const Color tealDark = Color(0xFF2BADA5);

  // Backgrounds (deep dark medical)
  static const Color bgDeep = Color(0xFF080E1A);
  static const Color bgSurface = Color(0xFF0F1826);
  static const Color bgCard = Color(0xFF141F30);
  static const Color bgCardAlt = Color(0xFF192438);
  static const Color bgBorder = Color(0xFF1E2D45);

  // Semantic
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);
  static const Color info = Color(0xFF60A5FA);

  // Text
  static const Color textPrimary = Color(0xFFF0F4FF);
  static const Color textSecondary = Color(0xFF8899BB);
  static const Color textMuted = Color(0xFF445577);

  // Risk level colors
  static const Color riskLow = Color(0xFF34D399);
  static const Color riskModerate = Color(0xFF4ECDC4);
  static const Color riskHigh = Color(0xFFFBBF24);
  static const Color riskCritical = Color(0xFFF87171);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ClaraColors.bgDeep,
        colorScheme: const ColorScheme.dark(
          primary: ClaraColors.teal,
          secondary: ClaraColors.navy,
          surface: ClaraColors.bgSurface,
          error: ClaraColors.danger,
        ),
        textTheme: GoogleFonts.dmSansTextTheme(
          ThemeData.dark().textTheme.apply(
                bodyColor: ClaraColors.textPrimary,
                displayColor: ClaraColors.textPrimary,
              ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: ClaraColors.bgSurface,
          foregroundColor: ClaraColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.dmSans(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: ClaraColors.textPrimary,
            letterSpacing: 0.2,
          ),
          iconTheme: const IconThemeData(color: ClaraColors.textSecondary),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: ClaraColors.bgCard,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: ClaraColors.bgBorder, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: ClaraColors.bgCard,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ClaraColors.bgBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ClaraColors.bgBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ClaraColors.teal, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ClaraColors.danger),
          ),
          labelStyle:
              const TextStyle(color: ClaraColors.textMuted, fontSize: 13),
          hintStyle:
              const TextStyle(color: ClaraColors.textMuted, fontSize: 13),
          prefixIconColor: ClaraColors.textMuted,
          suffixIconColor: ClaraColors.textMuted,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: ClaraColors.teal,
            foregroundColor: ClaraColors.bgDeep,
            elevation: 0,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: GoogleFonts.dmSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ClaraColors.teal,
            side: const BorderSide(color: ClaraColors.teal, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            minimumSize: const Size(double.infinity, 52),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: ClaraColors.bgBorder,
          thickness: 1,
        ),
        iconTheme: const IconThemeData(color: ClaraColors.textSecondary),
      );
}
