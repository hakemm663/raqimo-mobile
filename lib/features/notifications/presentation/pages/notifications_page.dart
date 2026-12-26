import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/push/push_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/attention_text.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notifications_cubit.dart';
import '../widgets/notification_type_style.dart';

/// The inbox: real events from the backend, newest first, grouped into Today /
/// Yesterday / Earlier. A row shows the type icon and colour, the event, when
/// it happened (Arabic digits and dates in Arabic), and an unread dot. Swipe a
/// row to mark it read; tap it to open the record (same routing as a push).
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().load();
  }

  void _open(AppNotification n) {
    context.read<NotificationsCubit>().markRead(n.id);
    unawaited(getIt<PushService>().openNotification(
      route: n.route,
      invoiceId: n.invoiceId,
      entityId: n.entityId,
      action: n.action,
      notificationId: n.id,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(
        title: l.notificationsTitle,
        actions: <Widget>[
          BlocSelector<NotificationsCubit, NotificationsState, int>(
            selector: (NotificationsState s) => s.unread,
            builder: (BuildContext context, int unread) => unread == 0
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () =>
                        context.read<NotificationsCubit>().markAllRead(),
                    child: Text(l.markAllRead),
                  ),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (BuildContext context, NotificationsState state) {
          if (state is NotificationsInitial) {
            return const _LoadingSkeleton();
          }

          final List<AppNotification> items = switch (state) {
            NotificationsLoaded(:final List<AppNotification> items) => items,
            NotificationsError(:final List<AppNotification> previous) =>
              previous,
            NotificationsInitial() => const <AppNotification>[],
          };

          if (state is NotificationsError && items.isEmpty) {
            final bool offline =
                state.message.toLowerCase().contains('internet');
            return offline
                ? RqErrorState.offline(
                    title: l.notifOfflineTitle,
                    message: state.message,
                    retryLabel: l.retry,
                    onRetry: () => context.read<NotificationsCubit>().load(),
                  )
                : RqErrorState(
                    title: l.notifErrorTitle,
                    message: state.message,
                    retryLabel: l.retry,
                    onRetry: () => context.read<NotificationsCubit>().load(),
                  );
          }

          if (items.isEmpty) {
            return RqEmptyState(
              icon: Icons.notifications_none_rounded,
              title: l.notificationsEmptyTitle,
              message: l.notificationsEmptyBody,
            );
          }

          final List<_Row> rows = _group(items, l);
          return RqRefresh(
            onRefresh: () => context.read<NotificationsCubit>().load(),
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, pageBottomPadding(context)),
              itemCount: rows.length,
              itemBuilder: (BuildContext context, int i) {
                final _Row row = rows[i];
                return switch (row) {
                  _HeaderRow(:final String label) => Padding(
                      padding: EdgeInsets.only(
                          top: i == 0 ? 0 : AppSpacing.lg,
                          bottom: AppSpacing.sm, left: 4),
                      child: Text(
                        label,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: AppColors.brand,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                      ),
                    ),
                  _ItemRow(:final AppNotification n) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _NotificationCard(n: n, onTap: () => _open(n)),
                    ),
                };
              },
            ),
          );
        },
      ),
    );
  }

  /// Flattens the items into header + item rows, grouped by day.
  List<_Row> _group(List<AppNotification> items, AppLocalizations l) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime yesterday = today.subtract(const Duration(days: 1));

    final List<_Row> rows = <_Row>[];
    String? current;
    for (final AppNotification n in items) {
      final DateTime day =
          DateTime(n.createdAt.year, n.createdAt.month, n.createdAt.day);
      final String bucket = day == today
          ? l.today
          : day == yesterday
              ? l.notifYesterday
              : l.notifEarlier;
      if (bucket != current) {
        current = bucket;
        rows.add(_HeaderRow(bucket));
      }
      rows.add(_ItemRow(n));
    }
    return rows;
  }
}

sealed class _Row {
  const _Row();
}

class _HeaderRow extends _Row {
  const _HeaderRow(this.label);
  final String label;
}

class _ItemRow extends _Row {
  const _ItemRow(this.n);
  final AppNotification n;
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.n, required this.onTap});

  final AppNotification n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final (IconData icon, Color color) = notificationTypeStyle(n.type, n.route);
    final String title = (ar ? n.titleAr : n.titleEn).trim();
    final String body = humanizeAttentionText((ar ? n.bodyAr : n.bodyEn).trim());
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final Widget card = RqCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      semanticLabel: '$title. $body',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          RqIconTile(color: color, icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight:
                                  n.isRead ? FontWeight.w500 : FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _when(context, n.createdAt),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: secondary),
                    ),
                    if (!n.isRead) ...<Widget>[
                      const SizedBox(width: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration:
                            BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                    ],
                  ],
                ),
                if (body.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: secondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (n.isRead) return card;
    // Swipe (either direction) to mark read.
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Dismissible(
      key: ValueKey<String>('notif-${n.id}'),
      background: _swipeBackground(l, Alignment.centerLeft),
      secondaryBackground: _swipeBackground(l, Alignment.centerRight),
      confirmDismiss: (_) async {
        unawaited(context.read<NotificationsCubit>().markRead(n.id));
        return false; // keep the row, now shown as read
      },
      child: card,
    );
  }

  Widget _swipeBackground(AppLocalizations l, Alignment alignment) => Container(
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.positive.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.done_all_rounded,
                size: 18, color: AppColors.positive),
            const SizedBox(width: 6),
            Text(l.notifMarkReadAction,
                style: const TextStyle(
                    color: AppColors.positive, fontWeight: FontWeight.w600)),
          ],
        ),
      );

  /// Relative time for recent rows, a day-month date for older ones. Digits
  /// follow the app language (Arabic-Indic in Arabic) via money_formatter.
  String _when(BuildContext context, DateTime t) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Duration d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return l.timeAgoNow;
    if (d.inMinutes < 60) return localDigits(l.timeAgoMinutes(d.inMinutes));
    if (d.inHours < 24) return localDigits(l.timeAgoHours(d.inHours));
    if (d.inDays < 7) return localDigits(l.timeAgoDays(d.inDays));
    return formatDayMonth(t);
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: 6,
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm),
        child: RqCard(
          padding: EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              RqSkeleton.circle(size: 40),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    RqSkeleton.line(width: double.infinity),
                    SizedBox(height: 8),
                    RqSkeleton.line(width: 160),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
