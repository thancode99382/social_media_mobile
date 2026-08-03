import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/extension/date_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/core/utils/share_post_helper.dart';
import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/widgets/comments_sheet.dart';

/// A single feed post with like, comment, share and delete actions.
class PostItem extends ConsumerWidget {
  final Post post;

  const PostItem({super.key, required this.post});

  // UI Constants
  static final double _avatarSize = 40.w;
  static final double _horizontalPadding = 10.w;
  static final double _iconSize = 20.w;
  static final double _spacingMedium = 16.h;
  static final double _spacingSmall = 4.w;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDark;
    final primaryIconColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    // The logged-in user, to decide if this post is "mine" (can delete).
    final currentUserId = ref.watch(currentUserProvider).valueOrNull?.uid;
    final isMine = currentUserId != null && post.userId == currentUserId;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, ref, primaryIconColor, isMine),
        SizedBox(height: _spacingSmall),
        _buildTitle(context),
        if (post.imageUrl != null && post.imageUrl!.isNotEmpty) ...[
          SizedBox(height: _spacingSmall),
          _buildPostImage(context),
        ],
        SizedBox(height: _spacingMedium),
        _buildActions(context, ref, primaryIconColor, isMine),
        SizedBox(height: _spacingSmall),
      ],
    );
  }

  Widget _buildHeader(
      BuildContext context, WidgetRef ref, Color primaryIconColor, bool isMine) {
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
                Text(post.username,
                    style: context.tt.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w900)),
                Text(
                  post.createdAt.timeAgo,
                  style: context.tt.bodySmall?.copyWith(
                    color: AppColors.gray600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (isMine)
            IconButton(
              icon: Icon(Icons.delete_outline,
                  size: _iconSize, color: primaryIconColor),
              onPressed: () => _confirmDelete(context, ref),
              tooltip: 'Delete post',
            )
          else
            Icon(
              Icons.more_horiz,
              size: _iconSize,
              color: primaryIconColor,
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete post?'),
        content: const Text('This will permanently remove your post.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final vm = ref.read(postVMProvider);
    final ok = await vm.deletePost(post.postId);

    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(vm.error ?? 'Failed to delete')));
    }
  }

  Widget _buildTitle(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Text(post.content, style: context.tt.titleSmall),
    );
  }

  Widget _buildAvatar(int targetCacheSize) {
    return SizedBox(
      width: _avatarSize,
      height: _avatarSize,
      child: ClipOval(
        child: post.userPhotoUrl != null && post.userPhotoUrl!.isNotEmpty
            ? Image.network(
                post.userPhotoUrl!,
                width: _avatarSize,
                height: _avatarSize,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.low,
                cacheWidth: targetCacheSize,
                cacheHeight: targetCacheSize,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return _avatarFallback();
                },
                errorBuilder: (context, error, stackTrace) {
                  return _avatarFallback();
                },
              )
            : _avatarFallback(),
      ),
    );
  }

  Widget _avatarFallback() {
    return Container(
      color: AppColors.gray300,
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        color: AppColors.gray600,
        size: _iconSize,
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
          post.imageUrl!,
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

  Widget _buildActions(
      BuildContext context, WidgetRef ref, Color primaryIconColor, bool isMine) {
    final isLiked = post.isLikedBy(
      ref.read(currentUserProvider).valueOrNull?.uid ?? '',
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Row(
        children: [
          _buildLikeAction(context, ref, isLiked),
          SizedBox(width: 24.w),
          _buildCommentAction(context),
          SizedBox(width: 24.w),
          _buildShareAction(context),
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

  Widget _buildLikeAction(BuildContext context, WidgetRef ref, bool isLiked) {
    final isDark = context.isDark;
    final iconColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textPrimary;

    return InkWell(
      onTap: () => ref.read(postVMProvider).toggleLike(
            post.postId,
            isLiked: !isLiked,
          ),
      child: Row(
        children: [
          Icon(
            isLiked ? Icons.favorite : Icons.favorite_border,
            size: _iconSize,
            color: isLiked ? AppColors.pink : iconColor,
          ),
          SizedBox(width: _spacingSmall),
          Text(
            post.likeCount > 0 ? _compactCount(post.likeCount) : '',
            style: TextStyle(
              fontSize: 12.sp,
              color: iconColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentAction(BuildContext context) {
    final isDark = context.isDark;
    final iconColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textPrimary;

    return InkWell(
      onTap: () => CommentsSheet.show(context, post.postId),
      child: Row(
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: _iconSize,
            color: iconColor,
          ),
          SizedBox(width: _spacingSmall),
          Text(
            post.commentCount > 0 ? _compactCount(post.commentCount) : '',
            style: TextStyle(
              fontSize: 12.sp,
              color: iconColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareAction(BuildContext context) {
    final isDark = context.isDark;
    final iconColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textPrimary;

    return InkWell(
      onTap: () => _showShareSheet(context),
      child: Row(
        children: [
          Icon(Icons.repeat, size: _iconSize, color: iconColor),
          SizedBox(width: _spacingSmall),
          Text(
            'Share',
            style: TextStyle(
              fontSize: 12.sp,
              color: iconColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showShareSheet(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor:
          context.isDark ? AppColors.darkBackground : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: const Text('Share via...'),
              subtitle: const Text('Share the link with other apps'),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                await SharePostHelper.share(post);
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Copy link'),
              subtitle: const Text('Copy the post link to your clipboard'),
              onTap: () async {
                await SharePostHelper.copyLink(post);
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Post link copied')),
                  );
                }
              },
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  /// Formats counts like 1200 -> "1.2K", 21000 -> "21K".
  String _compactCount(int count) {
    if (count < 1000) return '$count';
    if (count < 1000000) {
      final k = count / 1000;
      return k >= 100 ? '${k.round()}K' : '${k.toStringAsFixed(1)}K';
    }
    final m = count / 1000000;
    return m >= 100 ? '${m.round()}M' : '${m.toStringAsFixed(1)}M';
  }
}
