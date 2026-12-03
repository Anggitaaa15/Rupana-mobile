
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'appColors.dart';

class AppTextStyles {
  // Logo - Galada
  static final TextStyle logo = GoogleFonts.galada(
    fontSize: 36,
    color: AppColors.primary,
  );

  // Heading - Playfair Display
  static final TextStyle heading = GoogleFonts.playfairDisplay(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  // Subheading - Playfair Display
  static final TextStyle subHeading = GoogleFonts.playfairDisplay(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  // Body - DM Sans
  static final TextStyle body = GoogleFonts.dmSans(
    fontSize: 14,
    color: AppColors.black,
  );

  // Hint - DM Sans
  static final TextStyle hint = GoogleFonts.dmSans(
    fontSize: 14,
    color: AppColors.gray,
  );
}
