import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';

enum PostImageType { square, portrait, landscape }

class PostItem extends StatelessWidget {
  // Constants
  static const String _profileImageUrl = "https://i.pravatar.cc/150?img=3";
  static const String _postImageUrl =
      "https://i.pinimg.com/736x/d1/4a/35/d14a35f369e35fb74fda5545b784818b.jpg";
  static const String _userName = 'Angelina Hall';
  static const String _timeAgo = '2 hours ago';

  // UI Constants
  static final double _avatarSize = 40.w;
  static final double _horizontalPadding = 10.w;
  static final double _iconSize = 20.w;
  static final double _spacingMedium = 16.h;
  static final double _spacingSmall = 4.w;

  // Dynamic properties
  final PostImageType postType;
  final String? customImageUrl;
  final String? customUserName;

  const PostItem({
    super.key,
    this.postType = PostImageType.square,
    this.customImageUrl,
    this.customUserName,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final primaryIconColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, primaryIconColor),
        SizedBox(height: _spacingSmall),
        _buildTitle(context),
        SizedBox(height: _spacingSmall),
        _buildPostImage(context),
        SizedBox(height: _spacingMedium),
        _buildActions(context, primaryIconColor),
        SizedBox(height: _spacingSmall),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Color primaryIconColor) {
    final targetCacheSize =
        (_avatarSize * MediaQuery.of(context).devicePixelRatio).round();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Row(
        children: [
          _buildAvatar(targetCacheSize),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customUserName ?? _userName,
                    style: context.tt.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w900)),
                Text(
                  _timeAgo,
                  style: context.tt.bodySmall?.copyWith(
                    color: AppColors.gray600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.more_horiz,
            size: _iconSize,
            color: primaryIconColor,
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Text("I have just spent 3 amazing days in my home town!",
          style: context.tt.titleSmall),
    );
  }

  Widget _buildAvatar(int targetCacheSize) {
    return SizedBox(
      width: _avatarSize,
      height: _avatarSize,
      child: ClipOval(
        child: Image.network(
          _profileImageUrl,
          width: _avatarSize,
          height: _avatarSize,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.low,
          cacheWidth: targetCacheSize,
          cacheHeight: targetCacheSize,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: AppColors.gray300,
              alignment: Alignment.center,
              child: SizedBox(
                width: 14.w,
                height: 14.w,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  valueColor: AlwaysStoppedAnimation(AppColors.gray600),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.gray300,
              alignment: Alignment.center,
              child: Icon(
                Icons.person,
                color: AppColors.gray600,
                size: _iconSize,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPostImage(BuildContext context) {
    final postWidth = MediaQuery.of(context).size.width;
    final postDpr = MediaQuery.of(context).devicePixelRatio;
    final postCacheEdge = (postWidth * postDpr).round();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: double.infinity,
        maxHeight: 600.h, // Prevent extremely tall images
        minHeight: 200.h, // Ensure minimum height
      ),
      child: ClipRRect(
        child: Image.network(
          customImageUrl ?? _postImageUrl,
          width: double.infinity,
          fit: BoxFit.fitWidth, // Maintain aspect ratio, fit to width
          filterQuality: FilterQuality.low,
          cacheWidth: postCacheEdge,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              height: 300.h, // Placeholder height during loading
              color: AppColors.gray300,
              alignment: Alignment.center,
              child: SizedBox(
                width: 18.w,
                height: 18.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 1.8,
                  valueColor: AlwaysStoppedAnimation(AppColors.gray600),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 300.h, // Error state height
              color: AppColors.gray300,
              alignment: Alignment.center,
              child: Icon(
                Icons.broken_image_outlined,
                color: AppColors.gray600,
                size: 28.w,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, Color primaryIconColor) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Row(
        children: [
          _buildActionItem(context, Icons.favorite_border, '1.1K'),
          SizedBox(width: 24.w),
          _buildActionItem(context, Icons.chat_bubble_outline, '48'),
          SizedBox(width: 24.w),
          _buildActionItem(context, Icons.repeat, '37'),
          const Spacer(),
          Icon(
            Icons.bookmark_border,
            size: _iconSize,
            color: primaryIconColor,
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(BuildContext context, IconData icon, String count) {
    final isDark = context.isDark;
    final iconColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textPrimary;

    return Row(
      children: [
        Icon(
          icon,
          size: _iconSize,
          color: iconColor,
        ),
        SizedBox(width: _spacingSmall),
        Text(
          count,
          style: TextStyle(
            fontSize: 12.sp,
            color: iconColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
