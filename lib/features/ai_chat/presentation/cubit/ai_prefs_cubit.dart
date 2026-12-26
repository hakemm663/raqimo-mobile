import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/ai_prefs.dart';
import '../../domain/usecases/ai_prefs_usecases.dart';

class AiPrefsCubit extends Cubit<AiPrefs> {
  AiPrefsCubit(ReadAiPrefs read, this._save) : super(read());
  final SaveAiPrefs _save;

  Future<void> change(AiPrefs prefs) {
    emit(prefs);
    return _save(prefs);
  }
}
