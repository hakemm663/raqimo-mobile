import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import 'channels.dart';

abstract interface class ChannelsRepository {
  Future<Either<Failure, ChannelList>> getChannels();
  Future<Either<Failure, Unit>> setAi(String channelId, AiMode mode, String? instructions);
  Future<Either<Failure, FirstQuestions>> getQuestions(String channelId);

  /// Saves them on Meta. An empty list takes them away.
  Future<Either<Failure, Unit>> setQuestions(String channelId, List<String> questions);
  Future<Either<Failure, ChannelCatalogue>> getCatalogue(String channelId);

  /// Null [number]: products go as pictures again.
  Future<Either<Failure, Unit>> setCatalogue(String channelId, String? number, {required bool shown});
  Future<Either<Failure, AdsReport>> getAds(int days);
}
