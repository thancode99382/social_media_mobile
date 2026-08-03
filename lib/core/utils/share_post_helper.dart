import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:social_media_mobile/domain/entities/post.dart';

/// Helper for sharing posts — via the system share sheet (link / text)
/// or by copying the post link within the app.
class SharePostHelper {
  SharePostHelper._();

  /// Builds a shareable link for a post.
  static String postLink(Post post) {
    return 'https://zutto.app/post/${post.postId}';
  }

  /// Builds the share text for a post.
  static String shareText(Post post) {
    final author = post.username;
    final text = post.content;
    final likes = post.likeCount;
    final comments = post.commentCount;
    return 'Check out this post by @$author on Zutto!\n\n'
        '"$text"\n\n'
        '👍 $likes likes · 💬 $comments comments\n'
        '${postLink(post)}';
  }

  /// Opens the system share sheet (covers sharing via link or other apps).
  static Future<void> share(Post post) async {
    await SharePlus.instance.share(
      ShareParams(
        text: shareText(post),
        subject: 'Post by ${post.username} on Zutto',
      ),
    );
  }

  /// Copies the post link to the clipboard (share within the app).
  static Future<void> copyLink(Post post) async {
    await Clipboard.setData(ClipboardData(text: postLink(post)));
  }
}
