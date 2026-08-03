import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/domain/entities/user.dart';
import 'package:social_media_mobile/presentation/providers/auth_provider.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/widgets/post_item.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shows the logged-in user's profile and ONLY their published posts.
class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTab();
}

class _ProfileTab extends ConsumerState<ProfileTab> {
  Future<void> _handleLogout() async {
    final vm = ref.read(authVMProvider);

    await vm.logout();

    if (vm.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error!)),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logout successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
          child: Column(
            children: [
              //  Profile info section
              _buildProfileInfo(context, user),
              SizedBox(height: 30.h),
              _buildStatsRow(context, user),
              SizedBox(height: 30.h),
              _buildActionButtons(context, _handleLogout),
              SizedBox(height: 30.h),
              _buildTabBar(),
              SizedBox(height: 16.h),
              // Only the logged-in user's published posts.
              Expanded(child: _buildUserPosts(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInfo(BuildContext context, User? user) {
    final photoUrl = user?.photoUrl;
    final username = user?.username ?? 'You';
    final email = user?.email ?? '';

    return Row(
      children: [
        Container(
          width: 80.w,
          height: 80.h,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.gray300,
          ),
          child: ClipOval(
            child: photoUrl != null && photoUrl.isNotEmpty
                ? Image.network(
                    photoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const _ProfileFallbackAvatar(),
                  )
                : const _ProfileFallbackAvatar(),
          ),
        ),
        SizedBox(width: 20.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                username,
                style:
                    context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                email.isNotEmpty ? email : '@${username.toLowerCase()}',
                style: context.tt.bodySmall?.copyWith(color: AppColors.gray600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context, User? user) {
    final postCount = user == null
        ? 0
        : ref
                .watch(userPostsStreamProvider(user.uid))
                .valueOrNull
                ?.length ??
            0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildStatItem('$postCount', 'Posts', context),
        _buildStatItem('0', 'Following', context),
        _buildStatItem('0', 'Followers', context),
        _buildStatItem('0', 'Likes', context),
      ],
    );
  }

  Widget _buildStatItem(String count, String label, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          count,
          style: context.tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(label,
            style: context.tt.titleSmall?.copyWith(color: AppColors.gray600)),
      ],
    );
  }

  Widget _buildActionButtons(
      BuildContext context, Future<void> Function() onLogout) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 44.h,
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(15.r),
              border: Border.all(color: AppColors.gray200),
            ),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: AppColors.textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
                minimumSize: Size(double.infinity, 44.h),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                'Edit Profile',
                style: context.tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Container(
            height: 44.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [AppColors.pink, AppColors.primary],
              ),
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: ElevatedButton(
              onPressed: () async => await onLogout(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
                minimumSize: Size(double.infinity, 44.h),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                'Log Out',
                style: context.tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700, color: AppColors.textWhite),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildTabItem('Posts', true),
        _buildTabItem('About', false),
        _buildTabItem('Favorite', false),
      ],
    );
  }

  Widget _buildTabItem(String title, bool isActive) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: isActive
                ? (context.isDark
                    ? AppColors.darkTextPrimary
                    : Colors.black)
                : Colors.grey[500],
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: 20.w,
          height: 2.h,
          color: isActive
              ? (context.isDark ? AppColors.darkTextPrimary : Colors.black)
              : Colors.transparent,
        ),
      ],
    );
  }

  /// Streams the logged-in user's published posts (real-time).
  Widget _buildUserPosts(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      data: (user) {
        if (user == null) {
          return Center(
            child: Text(
              'Sign in to see your posts.',
              style: context.tt.bodyLarge
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          );
        }
        return _buildUserPostList(context, user.uid);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _buildRetry(
        context,
        message: 'Failed to load your profile',
        onRetry: () => ref.invalidate(currentUserProvider),
      ),
    );
  }

  /// Renders the real-time list of the given user's published posts.
  Widget _buildUserPostList(BuildContext context, String uid) {
    final posts = ref.watch(userPostsStreamProvider(uid));

    return posts.when(
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Text(
              'You haven\'t published any posts yet.',
              style: context.tt.bodyLarge
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          itemCount: list.length,
          itemBuilder: (context, index) => PostItem(post: list[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _buildRetry(
        context,
        message: 'Failed to load your posts',
        onRetry: () => ref.invalidate(userPostsStreamProvider(uid)),
      ),
    );
  }

  Widget _buildRetry(
    BuildContext context, {
    required String message,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.tt.bodyLarge?.copyWith(color: AppColors.error),
          ),
          SizedBox(height: 8.h),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _ProfileFallbackAvatar extends StatelessWidget {
  const _ProfileFallbackAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.gray300,
      alignment: Alignment.center,
      child: const Icon(
        Icons.person,
        color: AppColors.gray600,
        size: 40,
      ),
    );
  }
}
