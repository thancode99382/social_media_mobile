import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';

class Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Text(
            'Zutto',
            style:
                context.tt.displaySmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const Spacer(),
          // Use Material Symbols for adjustable weight/fill (bolder icon).
          Icon(
            CupertinoIcons.search,
            size: 26.w,
          )
        ],
      ),
    );
  }
}
