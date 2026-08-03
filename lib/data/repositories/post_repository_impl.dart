import 'package:social_media_mobile/data/datasources/remote/firebase/firestore/firestore_datasource.dart';
import 'package:social_media_mobile/domain/entities/comment.dart';
import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/domain/entities/user.dart' as domain;
import 'package:social_media_mobile/domain/repositories/post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  final FirestoreDatasource datasource;

  PostRepositoryImpl({required this.datasource});

  @override
  Stream<List<Post>> watchPosts() {
    return datasource.watchPosts().map(
          (models) => models.map((m) => m.toEntity()).toList(),
        );
  }

  @override
  Stream<List<Post>> watchUserPosts(String userId) {
    return datasource.watchUserPosts(userId).map(
          (models) => models.map((m) => m.toEntity()).toList(),
        );
  }

  @override
  Future<String> createPost({required String content, String? imageUrl}) {
    return datasource.createPost(content: content, imageUrl: imageUrl);
  }

  @override
  Future<void> deletePost(String postId) {
    return datasource.deletePost(postId);
  }

  @override
  Future<void> toggleLike(String postId, {required bool isLiked}) {
    return datasource.toggleLike(postId, isLiked: isLiked);
  }

  @override
  Stream<List<Comment>> watchComments(String postId) {
    return datasource.watchComments(postId).map(
          (models) => models.map((m) => m.toEntity()).toList(),
        );
  }

  @override
  Future<void> addComment(String postId, {required String content}) {
    return datasource.addComment(postId, content: content);
  }

  @override
  Future<domain.User> fetchCurrentUser() async {
    final model = await datasource.fetchCurrentUser();
    return model.toEntity();
  }
}
