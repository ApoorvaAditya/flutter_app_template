import 'package:fpdart/fpdart.dart';
import 'package:template/features/posts/domain/entities/post.dart';
import 'package:template/features/posts/domain/failures/posts_failure.dart';

/// Read access to posts. Never throws.
abstract interface class IPostsRepository {
  /// The latest posts (possibly empty).
  Future<Either<PostsFailure, List<Post>>> getPosts();
}
