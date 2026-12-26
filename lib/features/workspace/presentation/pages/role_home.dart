import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/presentation/pages/home_page.dart';
import '../cubit/workspace_cubits.dart';
import 'employee_home_page.dart';

/// The Home tab: employees land on their own day, never on finance screens.
/// The app shell has already loaded who this is, and shows its own loading and
/// error states, so there is no fallback that could show the wrong home.
class RoleHome extends StatelessWidget {
  const RoleHome({super.key});

  @override
  Widget build(BuildContext context) {
    final OsState<WorkspaceSnapshot> state =
        context.watch<WorkspaceCubit>().state;
    if (state is! OsLoaded<WorkspaceSnapshot>) return const SizedBox.shrink();
    return state.data.access.isEmployee
        ? EmployeeHomePage(snapshot: state.data)
        : const HomePage();
  }
}
