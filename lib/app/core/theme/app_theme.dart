import 'package:flutter/material.dart';

class AppTheme {

  static const Color primaryPurple = Color(0xFF5146D8);

  static const Color primaryPurpleDark = Color(0xFF4338CA);

  static const Color background = Color(0xFFF5F7FB);

  static const Color cardBackground = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF151827);

  static const Color textSecondary = Color(0xFF6B7280);

  static const Color dividerColor = Color(0xFFE5E7EB);

  static const Color lowGreen = Color(0xFF16865A);

  static const Color mediumOrange = Color(0xFFB7791F);

  static const Color highRed = Color(0xFFD64040);


  static ThemeData get lightTheme {

    return ThemeData(

      useMaterial3: true,

      scaffoldBackgroundColor: background,

      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        primary: primaryPurple,
        surface: cardBackground,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,

        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),

        iconTheme: IconThemeData(
          color: Colors.white,
        ),
      ),

      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 1,
        margin: EdgeInsets.zero,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(

        filled: true,

        fillColor: Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: dividerColor,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: dividerColor,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: primaryPurple,
            width: 1.5,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(

        style: ElevatedButton.styleFrom(

          backgroundColor: primaryPurple,

          foregroundColor: Colors.white,

          minimumSize: const Size.fromHeight(48),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),

          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: primaryPurple,

        labelStyle: const TextStyle(
          fontSize: 13,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      dividerColor: dividerColor,
    );
  }
}
