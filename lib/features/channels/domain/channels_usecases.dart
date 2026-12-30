import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import 'channels.dart';
import 'channels_repository.dart';

class GetChannels {
  const GetChannels(this._repo);
  final ChannelsRepository _repo;
  Future<Either<Failure, ChannelList>> call() => _repo.getChannels();
}

class SetChannelAi {
  const SetChannelAi(this._repo);
  final ChannelsRepository _repo;
  Future<Either<Failure, Unit>> call(String channelId, AiMode mode, String instructions) {
    final String text = instructions.trim();
    return _repo.setAi(channelId, mode, text.isEmpty ? null : text);
  }
}

class FirstQuestionsOf {
  const FirstQuestionsOf(this._repo);
  final ChannelsRepository _repo;
  Future<Either<Failure, FirstQuestions>> call(String channelId) => _repo.getQuestions(channelId);

  Future<Either<Failure, Unit>> save(String channelId, List<String> questions) =>
      _repo.setQuestions(channelId, <String>[
        for (final String q in questions)
          if (q.trim().isNotEmpty) q.trim(),
      ]);
}

class CatalogueOf {
  const CatalogueOf(this._repo);
  final ChannelsRepository _repo;
  Future<Either<Failure, ChannelCatalogue>> call(String channelId) => _repo.getCatalogue(channelId);
  Future<Either<Failure, Unit>> save(String channelId, String number, {required bool shown}) =>
      _repo.setCatalogue(channelId, number, shown: shown);
  Future<Either<Failure, Unit>> stop(String channelId) => _repo.setCatalogue(channelId, null, shown: false);
}

class GetAds {
  const GetAds(this._repo);
  final ChannelsRepository _repo;
  static const List<int> periods = <int>[7, 30, 90];
  Future<Either<Failure, AdsReport>> call(int days) => _repo.getAds(days);
}
