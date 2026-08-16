import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {

  static TextStyle heading1 = GoogleFonts.fraunces(
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );
  static TextStyle heading2 = GoogleFonts.fraunces(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );
  static TextStyle heading3 = GoogleFonts.fraunces(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );


  static TextStyle bodyLarge = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.normal,
  );
  static TextStyle bodyMedium = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );
  static TextStyle bodySmall = GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.normal,
  );
  static TextStyle button = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
}
