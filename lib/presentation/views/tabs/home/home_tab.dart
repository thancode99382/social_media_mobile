import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/posts_feed.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/stories_section.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/widgets/create_post_sheet.dart';
import 'header.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Header(),
              _buildStatusInput(context, ref),
              StoriesSection(),
              const PostsFeed(),
            ],
          ),
        ),
      ),
    );
  }

  /// "What's on your mind?" composer that opens the create-post sheet.
  Widget _buildStatusInput(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final photoUrl = user?.photoUrl;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: InkWell(
        onTap: () => CreatePostSheet.show(context),
        borderRadius: BorderRadius.circular(24.r),
        child: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: context.isDark ? AppColors.darkSurface : AppColors.gray50,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: AppColors.gray200),
          ),
          child: Row(
            children: [
              _StatusAvatar(photoUrl: photoUrl),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  "What's on your mind?",
                  style: context.tt.bodyLarge
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ),
              Icon(
                CupertinoIcons.camera_fill,
                size: 22.w,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusAvatar extends StatelessWidget {
  final String? photoUrl;

  const _StatusAvatar({this.photoUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.gray300,
      ),
      child: ClipOval(
        child: photoUrl != null && photoUrl!.isNotEmpty
            ? Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.gray300,
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        color: AppColors.gray600,
        size: 22.w,
      ),
    );
  }
}
