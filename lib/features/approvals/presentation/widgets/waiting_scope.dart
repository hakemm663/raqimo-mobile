import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../cubit/waiting_cubit.dart';

/// Keeps [WaitingCubit] in step with who is signed in and with live news, for
/// Home, Work and the page itself.
class WaitingScope extends StatelessWidget {
  const WaitingScope({required this.child, super.key});
  final Widget child;

  static void _follow(WaitingCubit waiting, OsState<WorkspaceSnapshot> workspace) {
    switch (workspace) {
      case OsLoaded<WorkspaceSnapshot>(:final WorkspaceSnapshot data):
        waiting.start(withLeave: data.access.isManager);
      // Signed out, or another business is opening.
      case OsLoading<WorkspaceSnapshot>():
        waiting.reset();
      case OsFailed<WorkspaceSnapshot>():
        break;
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider<WaitingCubit>(
        lazy: false,
        create: (BuildContext context) {
          final WaitingCubit waiting = getIt<WaitingCubit>();
          _follow(waiting, context.read<WorkspaceCubit>().state);
          return waiting;
        },
        child: BlocListener<WorkspaceCubit, OsState<WorkspaceSnapshot>>(
          listener: (BuildContext context, OsState<WorkspaceSnapshot> now) =>
              _follow(context.read<WaitingCubit>(), now),
          child: Builder(
            builder: (BuildContext context) => LiveRefresh(
              routes: const <String>{'approvals', 'leave'},
              onNews: () {
                if (context.read<WorkspaceCubit>().state is OsLoaded<WorkspaceSnapshot>) {
                  context.read<WaitingCubit>().load();
                }
              },
              child: child,
            ),
          ),
        ),
      );
}
