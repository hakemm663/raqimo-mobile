import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import 'data/post_activity_remote_data_source.dart';
import 'data/post_activity_repository_impl.dart';
import 'domain/entities/post_activity.dart';
import 'domain/repositories/post_activity_repository.dart';
import 'domain/usecases/post_activity_usecases.dart';
import 'presentation/cubit/post_activity_cubits.dart';

void registerPosts(GetIt getIt) {
  getIt
    ..registerLazySingleton<PostActivityRepository>(
        () => PostActivityRepositoryImpl(PostActivityRemoteDataSource(getIt<BackendApiClient>())))
    ..registerLazySingleton(() => GetSocialActivity(getIt()))
    ..registerLazySingleton(() => SyncSocialActivity(getIt()))
    ..registerLazySingleton(() => SetCommentMode(getIt()))
    ..registerLazySingleton(() => GetComments(getIt()))
    ..registerLazySingleton(() => AnswerComment(getIt()))
    ..registerFactory(() => SocialActivityCubit(getIt(), getIt(), getIt(), getIt()))
    // Of one post, or without it of every page.
    ..registerFactoryParam<CommentsCubit, PostStats?, void>((PostStats? post, _) =>
        CommentsCubit(getIt(), getIt(), getIt(), postId: post?.externalId, channelId: post?.channelId));
}
