import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/approvals/presentation/widgets/waiting_scope.dart';
import '../../features/workspace/presentation/cubit/workspace_cubits.dart';
import '../business/business_context.dart';
import '../di/injection.dart';

/// Who is signed in, for every page. It sits above the router: pages that open
/// over the tab bar, from Home or a notification, need it as much as the tabs.
class WorkspaceScope extends StatelessWidget {
  const WorkspaceScope({required this.child, super.key});
  final Widget child;

  static void _follow(WorkspaceCubit workspace, BusinessContextState business) {
    switch (business) {
      case BusinessContextLoaded(:final String businessId):
        workspace.loadFor(businessId);
      // Signed out: the next person must not start with this person's role.
      case BusinessContextInitial():
        workspace.reset();
      case BusinessContextLoading() || BusinessContextEmpty() || BusinessContextError():
        break;
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider<WorkspaceCubit>(
        lazy: false,
        create: (BuildContext context) {
          final WorkspaceCubit workspace = getIt<WorkspaceCubit>();
          _follow(workspace, context.read<BusinessContextCubit>().state);
          return workspace;
        },
        child: BlocListener<BusinessContextCubit, BusinessContextState>(
          listener: (BuildContext context, BusinessContextState now) => _follow(context.read<WorkspaceCubit>(), now),
          child: WaitingScope(child: child),
        ),
      );
}
