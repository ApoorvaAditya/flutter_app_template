import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:template/features/posts/domain/entities/post.dart';
import 'package:template/features/posts/domain/failures/posts_failure.dart';
import 'package:template/features/posts/domain/repositories/i_posts_repository.dart';
import 'package:template/infrastructure/network/guard_network.dart';

/// [IPostsRepository] backed by a [PostsRemoteDataSource].
///
/// Exception boundary: `guardNetwork` maps every transport and decoding error
/// to a `NetworkFailure`. A response containing any invalid post is a bad
/// response as a whole, never a partially wrong list.
@LazySingleton(as: IPostsRepository)
final class PostsRepositoryImpl implements IPostsRepository {
  /// Creates the repository.
  const new(this._remote);

  final PostsRemoteDataSource _remote;

  @override
  Future<Either<PostsFailure, List<Post>>> getPosts() async =>
      (await guardNetwork(_remote.getPosts))
          .mapLeft(PostsFailure.network)
          .flatMap(
            (dtos) =>
                Option.sequenceList(
                  dtos.map((dto) => dto.toDomain()).toList(),
                ).toEither(
                  () =>
                      const PostsFailure.network(NetworkFailure.badResponse()),
                ),
          );
}
