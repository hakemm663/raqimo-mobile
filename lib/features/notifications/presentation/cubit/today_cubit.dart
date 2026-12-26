import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/attention_item.dart';
import '../../domain/usecases/notifications_usecases.dart';

/// State for the owner/admin home "Today" action list. Four outcomes are kept
/// distinct so each can offer its own next step (CLAUDE.md / spec §3):
/// loading, loaded-with-items, empty (loaded but nothing to do), error and
/// offline. [TodayOffline] is separate from [TodayError] because the next
/// step differs — retry when back online vs. a generic failure.
sealed class TodayState {
  const TodayState();
}

class TodayLoading extends TodayState {
  const TodayLoading();
}

/// Loaded and there is at least one thing to act on.
class TodayLoaded extends TodayState {
  const TodayLoaded(this.items);
  final List<AttentionItem> items;
}

/// Loaded successfully, but nothing needs attention — a clean inbox, not a
/// failure. Never shown when a request errored.
class TodayEmpty extends TodayState {
  const TodayEmpty();
}

/// A real request failure (5xx / unexpected). [message] is user-facing.
class TodayError extends TodayState {
  const TodayError(this.message);
  final String message;
}

/// No connectivity. Distinct from [TodayError] so the UI can prompt to retry.
class TodayOffline extends TodayState {
  const TodayOffline();
}

/// Drives the home "Today" list. Loads [GetAttention], which the repository
/// already de-dupes by id so no item ever appears twice.
class TodayCubit extends Cubit<TodayState> {
  TodayCubit(this._getAttention) : super(const TodayLoading());

  final GetAttention _getAttention;

  Future<void> load() async {
    if (state is! TodayLoaded) emit(const TodayLoading());
    final result = await _getAttention(const NoParams());
    if (isClosed) return;
    // Offline: what is on screen stays.
    if (state is TodayLoaded && result.getLeft().toNullable() is NetworkFailure) return;
    result.fold(
      (Failure f) => emit(switch (f) {
        NetworkFailure() => const TodayOffline(),
        _ => TodayError(mapFailureToMessage(f, fallback: 'Could not load your day.')),
      }),
      (List<AttentionItem> items) =>
          emit(items.isEmpty ? const TodayEmpty() : TodayLoaded(items)),
    );
  }

  /// Quiet reload (e.g. live-refresh, pull-to-refresh): keeps the current list
  /// visible instead of flashing a skeleton.
  Future<void> refresh() => load();
}
