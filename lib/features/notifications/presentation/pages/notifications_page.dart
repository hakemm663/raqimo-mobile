import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/l10n/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../invoices/presentation/pages/invoice_detail_page.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notifications_cubit.dart';

/// The owner's inbox: real events from the backend (customer opened an
/// invoice, payment recorded, invoice overdue, …). Premium card-row design
/// matches the web notification panel (clean rows, type icon chips, readable
/// timestamps, clear unread treatment).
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
    final NotificationsCubit cubit = context.read<NotificationsCubit>();
    cubit.markRead(n.id);
    if (n.invoiceId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InvoiceDetailPage(invoiceId: n.invoiceId!),
        ),
      );
    } else if (n.type == 'overdue_alert' ||
        n.type == 'overdue_digest' ||
        n.type == 'installment_due' ||
        n.invoiceNumber != null) {
      context.go('/invoices');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: RaqimoAppBar(
        title: context.tr('Notifications', 'الإشعارات'),
        actions: <Widget>[
          BlocSelector<NotificationsCubit, NotificationsState, int>(
            selector: (NotificationsState s) => s.unread,
            builder: (BuildContext context, int unread) => unread == 0
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () =>
                        context.read<NotificationsCubit>().markAllRead(),
                    child: Text(context.tr('Mark all read', 'قراءة الكل')),
                  ),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (BuildContext context, NotificationsState state) {
          final List<AppNotification> items = switch (state) {
            NotificationsLoaded(:final List<AppNotification> items) => items,
            NotificationsError(:final List<AppNotification> previous) =>
              previous,
            NotificationsInitial() => const <AppNotification>[],
          };

          // Loading skeleton
          if (state is NotificationsInitial) {
            return _LoadingSkeleton(isDark: isDark);
          }

          // Error with no previous data
          if (state is NotificationsError && items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.negative.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.cloud_off_rounded,
                          size: 32, color: AppColors.negative),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<NotificationsCubit>().load(),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(context.tr('Retry', 'إعادة المحاولة')),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<NotificationsCubit>().load(),
            child: items.isEmpty
                ? _EmptyState(isDark: isDark)
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int i) =>
                        _NotificationCard(
                          n: items[i],
                          isDark: isDark,
                          onTap: () => _open(items[i]),
                        ),
                  ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Premium notification card — replaces plain ListTile with a rounded,
// bordered card that has a clear unread treatment (left accent bar + tinted
// background) and a type-specific gradient icon chip.
// ─────────────────────────────────────────────────────────────────────────

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.n,
    required this.isDark,
    required this.onTap,
  });

  final AppNotification n;
  final bool isDark;
  final VoidCallback onTap;

  /// Strip leading/trailing emoji codepoints — the type icon already signals
  /// the notification type (§1.10 no-emoji titles).
  static String _cleanTitle(String raw) =>
      raw
          .replaceAll(
            RegExp(r'[\u{1F000}-\u{1FFFF}\u{2600}-\u{27FF}]+', unicode: true),
            '',
          )
          .trim();

  static (IconData, Color) _typeStyle(String? type) => switch (type) {
        'payment_received' => (Icons.payments_outlined, AppColors.positive),
        'invoice_viewed' => (Icons.visibility_outlined, Colors.teal),
        'overdue_alert' ||
        'overdue_digest' =>
          (Icons.warning_amber_rounded, AppColors.negative),
        'installment_due' => (Icons.event_outlined, AppColors.brand),
        'subscription_activated' =>
          (Icons.workspace_premium_outlined, AppColors.brand),
        _ => (Icons.notifications_none_rounded, AppColors.darkTextSecondary),
      };

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = _typeStyle(n.type);
    final bool ar = context.isArabic;
    final String title = _cleanTitle(ar ? n.titleAr : n.titleEn);
    final String body = ar ? n.bodyAr : n.bodyEn;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: n.isRead
                ? (isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurface)
                : color.withValues(alpha: isDark ? 0.07 : 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: n.isRead
                  ? (isDark ? AppColors.darkBorder : AppColors.lightBorder)
                  : color.withValues(alpha: 0.30),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Type icon chip
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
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
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: n.isRead
                                        ? FontWeight.w500
                                        : FontWeight.w700,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _ago(context, n.createdAt),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                          ),
                          if (!n.isRead) ...<Widget>[
                            const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        body,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _ago(BuildContext context, DateTime t) {
    final Duration d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return context.tr('now', 'الآن');
    if (d.inHours < 1) return context.tr('${d.inMinutes}m', '${d.inMinutes} د');
    if (d.inDays < 1) return context.tr('${d.inHours}h', '${d.inHours} س');
    if (d.inDays < 7) return context.tr('${d.inDays}d', '${d.inDays} ي');
    return DateFormat.MMMd(context.isArabic ? 'ar' : 'en').format(t);
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Premium empty state — gradient icon + copy matching the web
// ─────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bool ar = context.isArabic;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    AppColors.brandBlue.withValues(alpha: 0.14),
                    AppColors.positive.withValues(alpha: 0.10),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.brandBlue.withValues(alpha: 0.20),
                ),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 36,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              ar ? 'لا توجد إشعارات بعد' : 'No notifications yet',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              ar
                  ? 'شارك رابط فاتورة وسنخبرك هنا عندما يفتحها عميلك.'
                  : "Share an invoice link and we'll tell you here when your customer opens it.",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Loading skeleton — 3 shimmer-like placeholder rows
// ─────────────────────────────────────────────────────────────────────────

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, __) => Container(
        height: 72,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.lightSurfaceAlt,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    height: 12,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.lightSurfaceAlt,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 10,
                    width: 140,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.lightSurfaceAlt,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
