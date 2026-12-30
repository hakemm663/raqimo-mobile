import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../core/api/backend_api_client.dart';
import 'data/post_activity_remote_data_source.dart';
import 'data/post_activity_repository_impl.dart';
import 'data/post_media_device.dart';
import 'data/post_media_repository_impl.dart';
import 'data/social_post_remote_data_source.dart';
import 'data/social_post_repository_impl.dart';
import 'domain/entities/post_activity.dart';
import 'domain/entities/social_post.dart';
import 'domain/repositories/post_activity_repository.dart';
import 'domain/repositories/post_media_repository.dart';
import 'domain/repositories/social_post_repository.dart';
import 'domain/usecases/post_activity_usecases.dart';
import 'domain/usecases/social_post_usecases.dart';
import 'presentation/cubit/composer_cubit.dart';
import 'presentation/cubit/post_activity_cubits.dart';
import 'presentation/cubit/posts_cubit.dart';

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
        CommentsCubit(getIt(), getIt(), getIt(), postId: post?.externalId, channelId: post?.channelId))
    ..registerLazySingleton(() => SocialPostRemoteDataSource(getIt<BackendApiClient>()))
    ..registerLazySingleton<SocialPostRepository>(() => SocialPostRepositoryImpl(getIt(), getIt()))
    ..registerLazySingleton<PostMediaRepository>(
        () => PostMediaRepositoryImpl(getIt(), PostMediaDevice(), http.Client()))
    ..registerLazySingleton(() => GetPosts(getIt()))
    ..registerLazySingleton(() => RemovePost(getIt()))
    ..registerLazySingleton(() => WritePost(getIt()))
    ..registerLazySingleton(() => UnfinishedPosts(getIt(), getIt()))
    ..registerLazySingleton(() => PrepareMedia(getIt()))
    ..registerLazySingleton(() => ShareToStatus(getIt()))
    ..registerLazySingleton(() => SendMedia(getIt()))
    ..registerFactory(() => PostsCubit(getIt(), getIt(), getIt(), getIt(), getIt()))
    ..registerFactoryParam<ComposerCubit, List<String>, SocialPost?>((List<String> channels, SocialPost? post) =>
        ComposerCubit(getIt(), getIt(), getIt(), getIt(), channels: channels, post: post));
}
