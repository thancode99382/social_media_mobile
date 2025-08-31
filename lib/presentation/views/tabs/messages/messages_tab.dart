import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/presentation/navigation/route_names.dart';
import 'package:social_media_mobile/presentation/providers/auth_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MessagesTab extends ConsumerWidget {
  const MessagesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            // Search bar
            _buildSearchBar(context),

            SizedBox(height: 16.h),

            // Messages list
            Expanded(
              child: _buildMessagesList(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Messages', style: context.tt.displayLarge),
          Icon(
            CupertinoIcons.pencil,
            size: 30.w,
            color: AppColors.gray600,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        height: 44.h,
        decoration: BoxDecoration(
          color: AppColors.gray100,
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search for messages or users',
            hintStyle:
                context.tt.titleMedium?.copyWith(color: AppColors.gray400),
            prefixIcon: ShaderMask(
              shaderCallback: (bound) =>
                  AppColors.primaryGradient.createShader(bound),
              child: Icon(
                CupertinoIcons.circle,
                size: 25.w,
                color: Colors.white,
              ),
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 12.h,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessagesList(BuildContext context) {
    final messages = _getMessagesData();

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return _buildMessageItem(message, context);
      },
    );
  }

  Widget _buildMessageItem(MessageData message, BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          // Profile picture
          Container(
            width: 50.w,
            height: 50.h,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gray300,
            ),
            child: ClipOval(
              child: Image.network(
                'https://scontent.fdad3-6.fna.fbcdn.net/v/t39.30808-6/474536299_1370206207680137_3465492254222797124_n.jpg?_nc_cat=110&ccb=1-7&_nc_sid=a5f93a&_nc_ohc=Ppr5aaymw00Q7kNvwFhS7gR&_nc_oc=AdnvwwjNQ4up-iIbS3qsI5xgu_p_daIg-AAceGAslX0rdHoNhMC-FTyACWlQdthBonJzwWHE1XgqjYBkm95BVAM4&_nc_zt=23&_nc_ht=scontent.fdad3-6.fna&_nc_gid=XTLnxDnXso8ciUjQIQZa2w&oh=00_AfW6bFm1KUfc5rXiAXMWIunxQGvJdm5p0c6tknqrsXgYtw&oe=68B88783',
                width: 50.w,
                height: 50.h,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.gray300,
                    child: Icon(
                      Icons.person,
                      size: 25.w,
                      color: AppColors.gray600,
                    ),
                  );
                },
              ),
            ),
          ),

          SizedBox(width: 12.w),

          // Message content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      message.name,
                      style: context.tt.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      message.time,
                      style: context.tt.labelSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        message.lastMessage,
                        style: context.tt.titleSmall
                            ?.copyWith(color: AppColors.gray500),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (message.unreadCount > 0) ...[
                      SizedBox(width: 8.w),
                      Container(
                        width: 20.w,
                        height: 20.h,
                        decoration: BoxDecoration(
                          color: message.unreadCount == 1
                              ? Colors.blue
                              : Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            message.unreadCount.toString(),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<MessageData> _getMessagesData() {
    return [
      MessageData(
        name: 'Fahime Rafiei',
        lastMessage: 'Of course! I will give you my books.',
        time: '5 min',
        profileImage: 'assets/fahime.jpg',
        unreadCount: 1,
      ),
      MessageData(
        name: 'John Smith',
        lastMessage: 'Hi we are going out tonight do you want to join us?',
        time: '10 min',
        profileImage: 'assets/john.jpg',
        unreadCount: 0,
      ),
      MessageData(
        name: 'Maria Carry',
        lastMessage: 'Elnaz when can you send my photos?',
        time: '15 min',
        profileImage: 'assets/maria.jpg',
        unreadCount: 2,
      ),
      MessageData(
        name: 'Fateme Rafiei',
        lastMessage: 'Darling please don\'t forget to eat your fruits',
        time: '1 hour',
        profileImage: 'assets/fateme.jpg',
        unreadCount: 0,
      ),
    ];
  }
}

class MessageData {
  final String name;
  final String lastMessage;
  final String time;
  final String profileImage;
  final int unreadCount;

  MessageData({
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.profileImage,
    required this.unreadCount,
  });
}
