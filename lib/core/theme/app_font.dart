import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';

class AppFonts {
  // Use Nunito as the primary font
  static const String primaryFamily = 'Nunito';

  // New: muted subtitle used in auth subtitles
  static TextStyle get subtitleMuted => GoogleFonts.nunito(
        fontSize: 16.sp,
        color: Colors.grey,
      );

  // for label
  static TextStyle get labelField => GoogleFonts.nunito(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      );

  // for label
  static TextStyle get primary14500 => GoogleFonts.nunito(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.primary,
      );
}
