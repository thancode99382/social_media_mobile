import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/presentation/navigation/route_names.dart';
import 'package:social_media_mobile/presentation/providers/auth_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationTab extends ConsumerWidget {
  const NotificationTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            SizedBox(height: 8.h),

            // Notifications list
            Expanded(
              child: _buildNotificationsList(context),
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
          Text(
            'Notifications',
            style: context.tt.displayLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList(BuildContext context) {
    final notifications = _getNotificationsData();

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notification = notifications[index];
        return _buildNotificationItem(notification, context);
      },
    );
  }

  Widget _buildNotificationItem(
      NotificationData notification, BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        color: notification.isRead
            ? Colors.transparent
            : Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile picture with notification type icon
          Stack(
            children: [
              Container(
                width: 50.w,
                height: 50.h,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gray300,
                ),
                child: ClipOval(
                  child: Image.network(
                    "https://scontent.fdad3-6.fna.fbcdn.net/v/t39.30808-6/474536299_1370206207680137_3465492254222797124_n.jpg?_nc_cat=110&ccb=1-7&_nc_sid=a5f93a&_nc_ohc=Ppr5aaymw00Q7kNvwFhS7gR&_nc_oc=AdnvwwjNQ4up-iIbS3qsI5xgu_p_daIg-AAceGAslX0rdHoNhMC-FTyACWlQdthBonJzwWHE1XgqjYBkm95BVAM4&_nc_zt=23&_nc_ht=scontent.fdad3-6.fna&_nc_gid=XTLnxDnXso8ciUjQIQZa2w&oh=00_AfW6bFm1KUfc5rXiAXMWIunxQGvJdm5p0c6tknqrsXgYtw&oe=68B88783",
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
              Positioned(
                bottom: -1.h,
                right: -1.w,
                child: Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    color: _getNotificationTypeColor(notification.type),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.w),
                  ),
                  child: Icon(
                    _getNotificationTypeIcon(notification.type),
                    size: 12.w,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(width: 12.w),

          // Notification content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: notification.userName,
                              style: context.tt.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(
                              text: ' ${notification.action}',
                              style: context.tt.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(
                      notification.time,
                      style: context.tt.labelMedium,
                    ),
                  ],
                ),
                if (notification.content != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    notification.content!,
                    style: context.tt.titleSmall
                        ?.copyWith(color: AppColors.gray600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Post thumbnail if applicable
          // Unread indicator
          if (!notification.isRead)
            Container(
              width: 8.w,
              height: 8.h,
              margin: EdgeInsets.only(left: 8.w, top: 4.h),
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  Color _getNotificationTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.like:
        return Colors.red;
      case NotificationType.comment:
        return Colors.blue;
      case NotificationType.follow:
        return Colors.green;
      case NotificationType.mention:
        return Colors.orange;
    }
  }

  IconData _getNotificationTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.like:
        return Icons.favorite;
      case NotificationType.comment:
        return Icons.chat_bubble;
      case NotificationType.follow:
        return Icons.person_add;
      case NotificationType.mention:
        return Icons.alternate_email;
    }
  }

  List<NotificationData> _getNotificationsData() {
    return [
      NotificationData(
        userName: 'Sarah Johnson',
        action: 'liked your post',
        time: '2m',
        profileImage: 'assets/sarah.jpg',
        postImage: 'assets/post1.jpg',
        type: NotificationType.like,
        isRead: false,
      ),
      NotificationData(
        userName: 'Mike Chen',
        action: 'commented on your photo',
        content: 'Amazing shot! Where was this taken?',
        time: '5m',
        profileImage: 'assets/mike.jpg',
        postImage: 'assets/post2.jpg',
        type: NotificationType.comment,
        isRead: false,
      ),
      NotificationData(
        userName: 'Emma Wilson',
        action: 'started following you',
        time: '15m',
        profileImage: 'assets/emma.jpg',
        type: NotificationType.follow,
        isRead: true,
      ),
      NotificationData(
        userName: 'Alex Rivera',
        action: 'mentioned you in a comment',
        content: '@you should definitely check this out!',
        time: '1h',
        profileImage: 'assets/alex.jpg',
        postImage: 'assets/post3.jpg',
        type: NotificationType.mention,
        isRead: true,
      ),
      NotificationData(
        userName: 'Lisa Park',
        action: 'liked your comment',
        content: 'Thanks for sharing your experience!',
        time: '2h',
        profileImage: 'assets/lisa.jpg',
        type: NotificationType.like,
        isRead: true,
      ),
      NotificationData(
        userName: 'David Kim',
        action: 'shared your post',
        time: '3h',
        profileImage: 'assets/david.jpg',
        postImage: 'assets/post4.jpg',
        type: NotificationType.comment,
        isRead: true,
      ),
      NotificationData(
        userName: 'Sophie Turner',
        action: 'started following you',
        time: '1d',
        profileImage: 'assets/sophie.jpg',
        type: NotificationType.follow,
        isRead: true,
      ),
    ];
  }
}

enum NotificationType {
  like,
  comment,
  follow,
  mention,
}

class NotificationData {
  final String userName;
  final String action;
  final String time;
  final String profileImage;
  final String? postImage;
  final String? content;
  final NotificationType type;
  final bool isRead;

  NotificationData({
    required this.userName,
    required this.action,
    required this.time,
    required this.profileImage,
    this.postImage,
    this.content,
    required this.type,
    required this.isRead,
  });
}
