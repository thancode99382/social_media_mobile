import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'widgets/story_item.dart';

class StoriesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: List.generate(10, (index) {
          final isAddNew = index == 0;
          return Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: StoryItem(
              name: isAddNew ? 'Add new' : 'User $index',
              profileImage:
                  isAddNew ? null : 'https://i.pravatar.cc/150?img=$index',
              isAddNew: isAddNew,
            ),
          );
        }),
      ),
    );
  }
}
