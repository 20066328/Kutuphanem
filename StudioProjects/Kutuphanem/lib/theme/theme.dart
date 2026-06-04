import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Renk Paleti (Slate & Indigo & Teal)
  static const Color darkBg = Color(0xFF0F172A);       // Slate 900 (Ana Arkaplan)
  static const Color cardBg = Color(0xFF1E293B);       // Slate 800 (Kartlar ve Kutular)
  static const Color borderCol = Color(0xFF334155);     // Slate 700 (Kenarlıklar)
  
  static const Color primary = Color(0xFF6366F1);       // Indigo 500 (Birincil Marka Rengi)
  static const Color secondary = Color(0xFF14B8A6);     // Teal 500 (Müsait Durumlar - Başarı)
  static const Color accent = Color(0xFFF59E0B);        // Amber 500 (Seçili / Beklemede Durumlar)
  static const Color error = Color(0xFFEF4444);         // Red 500 (Dolu / İptal)
  static const Color textPrimary = Color(0xFFF8FAFC);   // Slate 50 (Ana Metin)
  static const Color textSecondary = Color(0xFF94A3B8); // Slate 400 (İkincil Metin)

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        tertiary: accent,
        error: error,
        surface: cardBg,
      ),
      
      // Yazı Tipi (Inter)
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: textPrimary),
        headlineMedium: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, color: textPrimary),
        titleLarge: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary),
        bodyLarge: GoogleFonts.inter(fontSize: 16, color: textPrimary),
        bodyMedium: GoogleFonts.inter(fontSize: 14, color: textSecondary),
      ),

      // AppBar Teması
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),

      // Kart Teması
      cardTheme: ThemeData.dark().cardTheme.copyWith(
        color: cardBg,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderCol, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8),
      ),

      // Buton Teması
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // İkon Teması
      iconTheme: const IconThemeData(
        color: primary,
      ),

      // Girdi Teması (Input Decoration)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        hintStyle: const TextStyle(color: textSecondary),
        labelStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderCol),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderCol),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),
      
      // Bottom Sheet Teması
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: cardBg,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
