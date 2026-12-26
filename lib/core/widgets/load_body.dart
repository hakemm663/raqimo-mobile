import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../error/failure_text.dart';
import '../error/failures.dart';
import '../state/load_cubit.dart';
import '../theme/app_spacing.dart';
import '../ui/ui.dart';

/// The scrolling body of a page: loading, failed, or its slivers.
class LoadBody<C extends LoadCubit<T>, T> extends StatelessWidget {
  const LoadBody({required this.errorTitle, required this.slivers, super.key});
  final String errorTitle;
  final List<Widget> Function(T data) slivers;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final C cubit = context.read<C>();
    return RqRefresh(
      onRefresh: () => cubit.load(quiet: true),
      child: BlocBuilder<C, LoadState<T>>(
        builder: (_, LoadState<T> s) => CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: <Widget>[
            ...switch (s) {
              LoadBusy<T>() => <Widget>[
                  SliverPadding(
                    padding: AppSpacing.page,
                    sliver: SliverList.separated(
                      itemCount: 4,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, int i) => RqSkeleton(height: i == 0 ? 150 : 110, radius: 20),
                    ),
                  ),
                ],
              LoadFailed<T>(:final Failure failure) => <Widget>[
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: RqErrorState(
                        title: errorTitle, message: failureText(l, failure), retryLabel: l.retry, onRetry: cubit.load),
                  ),
                ],
              LoadDone<T>(:final T data) => slivers(data),
            },
            SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
          ],
        ),
      ),
    );
  }
}

/// One block of a page, with the page's side margins.
Widget pageBox(Widget child, {double top = AppSpacing.md}) => SliverPadding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, top, AppSpacing.lg, 0),
      sliver: SliverToBoxAdapter(child: child),
    );
