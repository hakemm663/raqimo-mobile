import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../cubit/home_state.dart';
import 'home_motion.dart';

/// Renders one Home [HomeSection] with a consistent loading / empty / error
/// shell, delegating the loaded case to [builder]. One failing endpoint only
/// affects its own card; the rest of the screen stays live.
///
/// The three placeholder states are branded: a gradient shimmer skeleton while
/// loading, a tasteful per-section empty state (never a full-screen takeover),
/// and an inline error with a retry affordance. States cross-fade into one
/// another (snapping instantly under reduced motion).
class HomeSectionView<T> extends StatelessWidget {
  const HomeSectionView({
    required this.section,
    required this.builder,
    this.title,
    this.onRetry,
    this.loading,
    this.empty,
    this.emptyMessage = 'Nothing to show yet.',
    this.emptyIcon = Icons.inbox_outlined,
    super.key,
  });

  final HomeSection<T> section;

  /// Builds the card body once data has arrived.
  final Widget Function(BuildContext context, T data) builder;

  /// Optional section heading shown above every state.
  final String? title;

  /// Called by the default error view's retry affordance.
  final VoidCallback? onRetry;

  /// Overrides for the default placeholders. [loading] lets each section pass
  /// a skeleton shaped like its own card.
  final Widget? loading;
  final Widget? empty;
  final String emptyMessage;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    // A stable key per state kind so AnimatedSwitcher cross-fades between
    // loading → data → empty/error, and doesn't re-fade on data refresh.
    final (Widget child, Key key) = switch (section) {
      SectionLoading<T>() => (
          loading ?? const _DefaultSkeleton(),
          const ValueKey<String>('loading'),
        ),
      SectionEmpty<T>() => (
          empty ?? _SectionEmpty(message: emptyMessage, icon: emptyIcon),
          const ValueKey<String>('empty'),
        ),
      SectionError<T>(:final String message) => (
          _SectionError(message: message, onRetry: onRetry),
          const ValueKey<String>('error'),
        ),
      SectionData<T>(:final T data) => (
          KeyedSubtree(
            key: const ValueKey<String>('data'),
            child: builder(context, data),
          ),
          const ValueKey<String>('data'),
        ),
    };

    final Widget switcher = AnimatedSwitcher(
      duration: prefersReducedMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: <Widget>[...previous, if (current != null) current],
      ),
      child: KeyedSubtree(key: key, child: child),
    );

    if (title == null) return switcher;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 4),
          child: Text(
            title!,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        switcher,
      ],
    );
  }
}

/// Generic branded shimmer used when a section doesn't pass a shaped skeleton.
class _DefaultSkeleton extends StatelessWidget {
  const _DefaultSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      children: <Widget>[
        SkeletonBlock(width: 120, height: 12),
        SizedBox(height: 14),
        SkeletonBlock(height: 18),
        SizedBox(height: 10),
        SkeletonBlock(width: 180, height: 12),
      ],
    );
  }
}

/// Tasteful per-section empty state: a soft brand-tinted glyph and a line of
/// copy. Deliberately card-sized — never a full-screen takeover.
class _SectionEmpty extends StatelessWidget {
  const _SectionEmpty({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: <Color>[
                    AppColors.brandBlue.withValues(alpha: 0.16),
                    AppColors.positive.withValues(alpha: 0.16),
                  ],
                ),
              ),
              child: Icon(icon, size: 20, color: AppColors.brandBlue),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline error with a retry affordance. Amber-tinted so it reads as
/// "recoverable", not a hard failure.
class _SectionError extends StatelessWidget {
  const _SectionError({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            const Icon(Icons.cloud_off_rounded,
                size: 20, color: AppColors.warning),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message,
                  style: Theme.of(context).textTheme.bodyMedium),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.brandBlue),
                child: const Text('Retry'),
              ),
          ],
        ),
      ),
    );
  }
}
