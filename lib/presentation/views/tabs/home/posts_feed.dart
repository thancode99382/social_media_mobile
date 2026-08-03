import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/widgets/post_item.dart';

/// Real-time feed of all published posts.
class PostsFeed extends ConsumerWidget {
  const PostsFeed({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postsStreamProvider);

    return posts.when(
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 24.w),
            child: Column(
              children: [
                Icon(
                  Icons.post_add_outlined,
                  size: 48.w,
                  color: AppColors.gray400,
                ),
                SizedBox(height: 12.h),
                Text(
                  'No posts yet. Be the first to share something!',
                  textAlign: TextAlign.center,
                  style: context.tt.bodyLarge
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }
        return ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(vertical: 16.w),
          children: [
            for (var i = 0; i < list.length; i++) ...[
              if (i > 0) SizedBox(height: 24.h),
              PostItem(post: list[i]),
            ],
          ],
        );
      },
      loading: () => Padding(
        padding: EdgeInsets.symmetric(vertical: 48.h),
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 24.w),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, size: 48.w, color: AppColors.error),
              SizedBox(height: 12.h),
              Text(
                'Failed to load posts',
                textAlign: TextAlign.center,
                style: context.tt.bodyLarge?.copyWith(color: AppColors.error),
              ),
              SizedBox(height: 8.h),
              TextButton.icon(
                onPressed: () => ref.invalidate(postsStreamProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
