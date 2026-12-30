import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/channels.dart';
import '../../domain/channels_usecases.dart';

typedef ChannelsView = ({ChannelList list, bool canChange});

class ChannelsCubit extends LoadCubit<ChannelsView> {
  ChannelsCubit(super._access, this._get);
  final GetChannels _get;

  @override
  Future<Either<Failure, ChannelsView>> fetch(WorkspaceAccess? access) async =>
      (await _get()).map((ChannelList list) => (list: list, canChange: access?.isManager ?? false));
}

typedef AdsView = ({AdsReport report, bool canConnect});

class AdsCubit extends LoadCubit<AdsView> {
  AdsCubit(super._access, this._get);
  final GetAds _get;
  int days = 30;

  Future<void> show(int period) {
    days = period;
    return load();
  }

  @override
  Future<Either<Failure, AdsView>> fetch(WorkspaceAccess? access) async =>
      (await _get(days)).map((AdsReport report) => (report: report, canConnect: access?.isManager ?? false));
}
