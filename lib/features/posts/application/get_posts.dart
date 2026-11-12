import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/posts/domain/entities/post.dart';
import 'package:template/features/posts/domain/failures/posts_failure.dart';
import 'package:template/features/posts/domain/repositories/i_posts_repository.dart';

/// Loads the latest posts.
@injectable
class GetPosts implements UseCase<PostsFailure, List<Post>, NoParams> {
  /// Creates the use case on top of [_repository].
  const new(this._repository);

  final IPostsRepository _repository;

  @override
  Future<Either<PostsFailure, List<Post>>> call(NoParams params) =>
      _repository.getPosts();
}
