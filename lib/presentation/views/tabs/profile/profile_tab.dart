import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/presentation/providers/auth_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';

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
    return Scaffold(
      // appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
          child: Column(
            children: [
              //  Profile info section
              _buildProfileInfo(context),
              SizedBox(height: 30.h),
              _buildStatsRow(context),
              SizedBox(height: 30.h),
              _buildActionButtons(context, _handleLogout),
              SizedBox(height: 30.h),
              _buildTabBar()
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildProfileInfo(BuildContext context) {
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
          child: Image.network(
            'https://scontent.fdad3-6.fna.fbcdn.net/v/t39.30808-6/474536299_1370206207680137_3465492254222797124_n.jpg?_nc_cat=110&ccb=1-7&_nc_sid=a5f93a&_nc_ohc=Ppr5aaymw00Q7kNvwFhS7gR&_nc_oc=AdnvwwjNQ4up-iIbS3qsI5xgu_p_daIg-AAceGAslX0rdHoNhMC-FTyACWlQdthBonJzwWHE1XgqjYBkm95BVAM4&_nc_zt=23&_nc_ht=scontent.fdad3-6.fna&_nc_gid=XTLnxDnXso8ciUjQIQZa2w&oh=00_AfW6bFm1KUfc5rXiAXMWIunxQGvJdm5p0c6tknqrsXgYtw&oe=68B88783',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.error,
                color: AppColors.error,
                size: 40,
              );
            },
          ),
        ),
      ),
      SizedBox(width: 20.w),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Annee Adams',
            style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            '@anne.adams99',
            style: context.tt.bodySmall?.copyWith(color: AppColors.gray600),
          ),
          Text(
            'San Jose, CA',
            style: context.tt.bodyMedium,
          ),
        ],
      )
    ],
  );
}

Widget _buildStatsRow(BuildContext context) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      _buildStatItem('24K', 'Posts', context),
      _buildStatItem('582', 'Following', context),
      _buildStatItem('2129', 'Followers', context),
      _buildStatItem('91', 'Likes', context),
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
    BuildContext context, Future<void> Function() onMessagePressed) {
  return Row(
    children: [
      Expanded(
        child: Container(
          height: 44.h,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: ElevatedButton(
            onPressed: () {},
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
              'Follow',
              style: context.tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700, color: AppColors.textWhite),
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
            onPressed: () async => await onMessagePressed(),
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
              'Message',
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
      _buildTabItem('Photo', true),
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
          color: isActive ? Colors.black : Colors.grey[500],
        ),
      ),
      SizedBox(height: 8.h),
      Container(
        width: 20.w,
        height: 2.h,
        color: isActive ? Colors.black : Colors.transparent,
      ),
    ],
  );
}
