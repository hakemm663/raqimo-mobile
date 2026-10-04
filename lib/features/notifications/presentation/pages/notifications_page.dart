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
/// invoice, payment recorded, invoice overdue, …). Tapping one opens the
/// invoice it is about.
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
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => InvoiceDetailPage(invoiceId: n.invoiceId!)));
    } else if (n.type == 'overdue_alert' || n.type == 'overdue_digest' || n.type == 'installment_due' || n.invoiceNumber != null) {
      context.go('/invoices');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RaqimoAppBar(
        title: context.tr('Notifications', 'الإشعارات'),
        actions: <Widget>[
          BlocSelector<NotificationsCubit, NotificationsState, int>(
            selector: (NotificationsState s) => s.unread,
            builder: (BuildContext context, int unread) => unread == 0
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () => context.read<NotificationsCubit>().markAllRead(),
                    child: Text(context.tr('Mark all read', 'قراءة الكل')),
                  ),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (BuildContext context, NotificationsState state) {
          final List<AppNotification> items = switch (state) {
            NotificationsLoaded(:final List<AppNotification> items) => items,
            NotificationsError(:final List<AppNotification> previous) => previous,
            NotificationsInitial() => const <AppNotification>[],
          };
          if (state is NotificationsInitial) return const Center(child: CircularProgressIndicator());
          if (state is NotificationsError && items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  Text(state.message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<NotificationsCubit>().load(),
                    child: Text(context.tr('Retry', 'إعادة المحاولة')),
                  ),
                ]),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<NotificationsCubit>().load(),
            child: items.isEmpty
                ? ListView(children: <Widget>[
                    const SizedBox(height: 120),
                    const Icon(Icons.notifications_none_rounded, size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    Center(child: Text(context.tr('No notifications yet', 'لا توجد إشعارات بعد'), style: Theme.of(context).textTheme.titleMedium)),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        context.tr("Share an invoice link and we'll tell you here when your customer opens it.",
                            'شارك رابط فاتورة وسنخبرك هنا عندما يفتحها عميلك.'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ])
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (BuildContext context, int i) => _NotificationTile(n: items[i], onTap: () => _open(items[i])),
                  ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n, required this.onTap});
  final AppNotification n;
  final VoidCallback onTap;

  /// Strip leading/trailing emoji codepoints from a notification title so
  /// the backend's catalog copy is shown exactly once (without the emoji the
  /// backend may embed). The icon in the leading avatar already signals the
  /// type, so the emoji in the text is redundant.
  static String _cleanTitle(String raw) =>
      raw.replaceAll(RegExp(r'[\u{1F000}-\u{1FFFF}\u{2600}-\u{27FF}]+', unicode: true), '').trim();

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (n.type) {
      'payment_received' => (Icons.payments_outlined, AppColors.positive),
      'invoice_viewed' => (Icons.visibility_outlined, Colors.teal),
      'overdue_alert' || 'overdue_digest' =>
        (Icons.warning_amber_rounded, AppColors.negative),
      'installment_due' => (Icons.event_outlined, AppColors.brand),
      'subscription_activated' =>
        (Icons.workspace_premium_outlined, AppColors.brand),
      _ => (Icons.notifications_none_rounded, Colors.grey),
    };
    final bool ar = context.isArabic;
    // Use backend catalog copy; strip any embedded emoji (§1.10).
    final String title = _cleanTitle(ar ? n.titleAr : n.titleEn);
    final String body = ar ? n.bodyAr : n.bodyEn;
    return ListTile(
      onTap: onTap,
      tileColor: n.isRead
          ? null
          : AppColors.brand.withValues(alpha: 0.05),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700),
      ),
      subtitle: Text(body, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(_ago(context, n.createdAt), style: Theme.of(context).textTheme.bodySmall),
          if (!n.isRead) ...<Widget>[
            const SizedBox(height: 6),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.brand,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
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
