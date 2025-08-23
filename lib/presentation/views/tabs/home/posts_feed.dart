import 'package:flutter/material.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/widgets/post_item.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PostsFeed extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 16.w),
      children: [
        const PostItem(
          customUserName: 'Alice Cooper',
          customImageUrl:
              'https://picsum.photos/800/600?random=1', // Natural 4:3 ratio
        ),
        SizedBox(height: 24.h),
        const PostItem(
          customUserName: 'Bob Wilson',
          customImageUrl:
              'https://picsum.photos/800/1200?random=2', // Natural 2:3 ratio
        ),
        SizedBox(height: 24.h),
        const PostItem(
          customUserName: 'Carol Davis',
          customImageUrl:
              'https://picsum.photos/800/450?random=3', // Natural 16:9 ratio
        ),
      ],
    );
  }
}
