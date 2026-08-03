import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFontTheme {
  // Use Nunito as the primary font
  static const String primaryFamily = 'Nunito';

  // Headings
  static TextStyle get h1 => GoogleFonts.nunito(
        fontSize: 32.sp,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  static TextStyle get h2 => GoogleFonts.nunito(
        fontSize: 28.sp,
        fontWeight: FontWeight.w700,
        height: 1.25,
      );

  static TextStyle get h3 => GoogleFonts.nunito(
        fontSize: 24.sp,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static TextStyle get h4 => GoogleFonts.nunito(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static TextStyle get h5 => GoogleFonts.nunito(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        height: 1.35,
      );

  static TextStyle get h6 => GoogleFonts.nunito(
        fontWeight: FontWeight.w600,
        height: 1.35,
      );

  // Subtitles
  static TextStyle get subtitle1 => GoogleFonts.nunito(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  static TextStyle get subtitle2 => GoogleFonts.nunito(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  // New: muted subtitle used in auth subtitles
  static TextStyle get subtitleMuted => GoogleFonts.nunito(
        fontSize: 16.sp,
        color: Colors.grey,
      );

  // Body
  static TextStyle get body1 => GoogleFonts.nunito(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  static TextStyle get body2 => GoogleFonts.nunito(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  // Caption
  static TextStyle get caption => GoogleFonts.nunito(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        height: 1.4,
      );

  // Overline
  static TextStyle get overline => GoogleFonts.nunito(
        fontSize: 10.sp,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.2,
        height: 1.3,
      );

  // Button
  static TextStyle get button => GoogleFonts.nunito(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.5,
      );

  // TextTheme for MaterialApp
  static TextTheme get textTheme => TextTheme(
        displayLarge: h1,
        displayMedium: h2,
        displaySmall: h3,
        headlineMedium: h4,
        headlineSmall: h5,
        titleLarge: h6,
        titleMedium: subtitle1,
        titleSmall: subtitle2,
        bodyLarge: body1,
        bodyMedium: body2,
        bodySmall: caption,
        labelLarge: button,
        labelSmall: overline,
      );
}
