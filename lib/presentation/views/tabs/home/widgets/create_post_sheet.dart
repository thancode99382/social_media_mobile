import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';

/// Bottom sheet for composing and publishing a new post.
class CreatePostSheet extends ConsumerStatefulWidget {
  const CreatePostSheet({super.key});

  /// Opens the compose post bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.isDark ? AppColors.darkBackground : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const CreatePostSheet(),
    );
  }

  @override
  ConsumerState<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends ConsumerState<CreatePostSheet> {
  final _contentController = TextEditingController();
  final _imageUrlController = TextEditingController();

  @override
  void dispose() {
    _contentController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;

    final imageUrl = _imageUrlController.text.trim();
    final vm = ref.read(postVMProvider);
    final ok = await vm.createPost(
      content: content,
      imageUrl: imageUrl.isEmpty ? null : imageUrl,
    );

    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(vm.error ?? 'Failed to post')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(postVMProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Padding(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 16.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Create Post', style: context.tt.titleLarge),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              _Avatar(userPhotoUrl: user?.photoUrl, username: user?.username),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  user?.username ?? 'You',
                  style: context.tt.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          TextField(
            controller: _contentController,
            autofocus: true,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(
              hintText: "What's on your mind?",
              hintStyle: context.tt.bodyLarge
                  ?.copyWith(color: AppColors.textSecondary),
              border: InputBorder.none,
            ),
          ),
          TextField(
            controller: _imageUrlController,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: 'Add image URL (optional)',
              hintStyle: context.tt.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
              prefixIcon: const Icon(Icons.image_outlined),
              filled: true,
              fillColor:
                  context.isDark ? AppColors.darkSurface : AppColors.gray50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: vm.isPosting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: vm.isPosting
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text('Post', style: context.tt.labelLarge),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? userPhotoUrl;
  final String? username;

  const _Avatar({this.userPhotoUrl, this.username});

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
        child: userPhotoUrl != null && userPhotoUrl!.isNotEmpty
            ? Image.network(
                userPhotoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _fallback(context),
              )
            : _fallback(context),
      ),
    );
  }

  Widget _fallback(BuildContext context) {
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
