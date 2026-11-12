part of 'posts_bloc.dart';

/// Every state the posts screen can be in. `loaded` always has at least one
/// post; an empty result is its own state.
@freezed
sealed class PostsState with _$PostsState {
  /// Nothing requested yet.
  const factory initial() = PostsInitial;

  /// Loading.
  const factory loading() = PostsLoading;

  /// Loaded, and there are no posts.
  const factory empty() = PostsEmpty;

  /// At least one post.
  const factory loaded(NonEmptyList<Post> posts) = PostsLoaded;

  /// Loading failed; dispatch [PostsEvent.started] to retry.
  const factory error(PostsFailure failure) = PostsError;
}
