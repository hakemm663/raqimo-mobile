import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/consent.dart';
import '../../domain/usecases/consent_usecases.dart';

/// [consents] is null for a role the server does not show them to.
typedef ConsentView = ({Consents? consents, bool canWrite});

class ConsentCubit extends LoadCubit<ConsentView> {
  ConsentCubit(this._get, this._save, super._access, this.customerId);
  final GetConsents _get;
  final SaveConsent _save;
  final String customerId;

  @override
  Future<Either<Failure, ConsentView>> fetch(WorkspaceAccess? access) async {
    final bool sees = switch (access?.role) {
      WorkRole.owner || WorkRole.admin || WorkRole.sales => true,
      _ => false,
    };
    if (!sees) return right((consents: null, canWrite: false));
    return (await _get(customerId)).map((Consents c) => (consents: c, canWrite: access!.canWrite('crm')));
  }

  /// Null when it is saved.
  Future<Failure?> set(ConsentChannel channel, {required bool granted}) async {
    final Either<Failure, Consents> r = await _save(customerId, channel, granted: granted);
    if (isClosed) return null;
    return r.fold((Failure f) => f, (Consents c) {
      if (state case LoadDone<ConsentView>(:final ConsentView data)) {
        emit(LoadDone<ConsentView>((consents: c, canWrite: data.canWrite)));
      }
      return null;
    });
  }
}
