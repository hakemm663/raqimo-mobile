import 'package:fpdart/fpdart.dart';

import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../domain/channels.dart';
import '../domain/channels_repository.dart';
import 'channels_remote_data_source.dart';

class ChannelsRepositoryImpl implements ChannelsRepository {
  const ChannelsRepositoryImpl(this._remote);
  final ChannelsRemoteDataSource _remote;

  @override
  Future<Either<Failure, ChannelList>> getChannels() => guardApi(_remote.getChannels);
  @override
  Future<Either<Failure, Unit>> setAi(String channelId, AiMode mode, String? instructions) =>
      guardApiUnit(() => _remote.setAi(channelId, mode, instructions));
  @override
  Future<Either<Failure, FirstQuestions>> getQuestions(String channelId) =>
      guardApi(() => _remote.getQuestions(channelId));
  @override
  Future<Either<Failure, Unit>> setQuestions(String channelId, List<String> questions) =>
      guardApiUnit(() => _remote.setQuestions(channelId, questions));
  @override
  Future<Either<Failure, ChannelCatalogue>> getCatalogue(String channelId) =>
      guardApi(() => _remote.getCatalogue(channelId));
  @override
  Future<Either<Failure, Unit>> setCatalogue(String channelId, String? number, {required bool shown}) =>
      guardApiUnit(() => _remote.setCatalogue(channelId, number, shown: shown));
  @override
  Future<Either<Failure, AdsReport>> getAds(int days) => guardApi(() => _remote.getAds(days));
}
