import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/live/notification_banner.dart';
import '../../../../core/push/push_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../domain/attention_text.dart';
import 'notification_type_style.dart';

/// Hosts the Raqimo in-app banner: while the app is open, a new notification
/// slides down from the top over [child] instead of the system banner. One at
/// a time, [RqMotion.bannerStay] on screen, swipe up to close, tap to open the
/// record. Announced to screen readers, reduced-motion aware, RTL-correct,
/// inside the top safe area.
///
/// The lead wraps the app's content with one of these (see wiring notes).
class NotificationBannerHost extends StatefulWidget {
  const NotificationBannerHost({
    required this.bus,
    required this.child,
    super.key,
  });

  final NotificationBannerBus bus;
  final Widget child;

  @override
  State<NotificationBannerHost> createState() => _NotificationBannerHostState();
}

class _NotificationBannerHostState extends State<NotificationBannerHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: RqMotion.banner,
  );
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, -1.2),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: RqMotion.standard));

  final Queue<NotificationBanner> _queue = Queue<NotificationBanner>();
  NotificationBanner? _current;
  Timer? _timer;
  StreamSubscription<NotificationBanner>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.bus.stream.listen(_enqueue);
  }

  void _enqueue(NotificationBanner banner) {
    _queue.addLast(banner);
    if (_current == null) _showNext();
  }

  void _showNext() {
    if (_queue.isEmpty) {
      setState(() => _current = null);
      return;
    }
    setState(() => _current = _queue.removeFirst());
    _controller.duration = RqMotion.of(context, RqMotion.banner);
    _controller.forward(from: 0);
    _timer?.cancel();
    _timer = Timer(RqMotion.bannerStay, _dismiss);
  }

  Future<void> _dismiss() async {
    _timer?.cancel();
    if (_current == null) return;
    await _controller.reverse();
    if (!mounted) return;
    _showNext();
  }

  /// A swipe-up removed the banner view already; just advance the queue.
  void _onSwipedAway() {
    _timer?.cancel();
    _showNext();
  }

  void _onTap() {
    final NotificationBanner b = _current!;
    _timer?.cancel();
    _controller.reverse();
    // Opens the record, marks it read, switches business if needed.
    getIt<PushService>().openNotification(
      route: b.route,
      invoiceId: b.invoiceId,
      entityId: b.entityId,
      action: b.action,
      notificationId: b.id,
      businessId: b.businessId,
    );
    _showNext();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NotificationBanner? banner = _current;
    return Stack(
      children: <Widget>[
        widget.child,
        if (banner != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: SlideTransition(
                position: _offset,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: _BannerCard(
                    banner: banner,
                    onTap: _onTap,
                    onSwipedAway: _onSwipedAway,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.banner,
    required this.onTap,
    required this.onSwipedAway,
  });

  final NotificationBanner banner;
  final VoidCallback onTap;
  final VoidCallback onSwipedAway;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final String title = ar ? banner.titleAr : banner.titleEn;
    final String body = humanizeAttentionText(ar ? banner.bodyAr : banner.bodyEn);
    final (IconData icon, Color color) = notificationTypeStyle(banner.type, banner.route);
    final Color onSurface =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Semantics(
      liveRegion: true,
      button: true,
      label: '$title. $body',
      child: Dismissible(
        key: ValueKey<String>('banner-${banner.id}'),
        direction: DismissDirection.up,
        onDismissed: (_) => onSwipedAway(),
        child: RqGlass(
          radius: BorderRadius.circular(18),
          builder: (BuildContext context, bool blurred) => Material(
            color: (isDark ? AppColors.darkSurface : AppColors.lightSurface)
                .withValues(alpha: blurred ? 0.82 : 1),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    RqIconTile(color: color, icon: icon),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: onSurface,
                                ),
                          ),
                          if (body.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
