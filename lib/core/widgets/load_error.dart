import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../error/failure_text.dart';
import '../error/failures.dart';
import '../ui/ui.dart';

/// A page that could not load: why, and what can be done. Trying again helps
/// when the line dropped, never when this type of business has no such page.
class LoadErrorState extends StatelessWidget {
  const LoadErrorState({required this.title, required this.failure, required this.onRetry, super.key});
  final String title;
  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (failure case ServerFailure(code: 'module_not_for_type')) {
      return RqEmptyState(
        icon: Icons.storefront_outlined,
        title: l.notForTypeTitle,
        message: l.notForTypeBody,
        actionLabel: l.goBack,
        onAction: () => context.canPop() ? context.pop() : context.go('/home'),
      );
    }
    return RqErrorState(
      title: title,
      message: failureText(l, failure),
      offline: failure is NetworkFailure,
      icon: failure is NetworkFailure ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
      retryLabel: l.retry,
      onRetry: onRetry,
    );
  }
}
