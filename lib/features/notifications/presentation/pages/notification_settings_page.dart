import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/notification_settings.dart';
import '../cubit/notification_settings_cubit.dart';
import '../cubit/notification_settings_state.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationSettingsCubit>(
      create: (_) => getIt<NotificationSettingsCubit>()..load(),
      child: const _NotificationSettingsView(),
    );
  }
}

class _NotificationSettingsView extends StatelessWidget {
  const _NotificationSettingsView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RaqimoAppBar(title: l.notifSettingsTitle),
      body: BlocBuilder<NotificationSettingsCubit, NotificationSettingsState>(
        builder: (BuildContext context, NotificationSettingsState state) {
          return switch (state) {
            NotificationSettingsInitial() ||
            NotificationSettingsLoading() =>
              const Center(child: CircularProgressIndicator()),
            NotificationSettingsError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.error_outline,
                          size: 48, color: AppColors.negative),
                      const SizedBox(height: 12),
                      Text(message,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => context
                            .read<NotificationSettingsCubit>()
                            .load(),
                        child: Text(l.retry),
                      ),
                    ],
                  ),
                ),
              ),
            NotificationSettingsLoaded(:final settings) =>
              _LoadedBody(settings: settings),
          };
        },
      ),
    );
  }
}

class _LoadedBody extends StatelessWidget {
  const _LoadedBody({required this.settings});
  final NotificationSettings settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: <Widget>[
        // ── OS permission banner ──────────────────────────────────────────
        if (!settings.osPermissionGranted)
          _PermissionBanner(l: l),
        if (!settings.osPermissionGranted) const SizedBox(height: 12),

        // ── Master toggle ─────────────────────────────────────────────────
        Card(
          child: SwitchListTile.adaptive(
            value: settings.masterEnabled,
            onChanged: (bool v) =>
                context.read<NotificationSettingsCubit>().setMaster(v),
            title: Text(
              l.notifSettingsMasterLabel,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(l.notifSettingsMasterSubtitle,
                style: Theme.of(context).textTheme.bodySmall),
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.brand.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.notifications_outlined,
                  color: AppColors.brand, size: 20),
            ),
            activeThumbColor: AppColors.brand,
          ),
        ),

        const SizedBox(height: 20),

        // ── Per-type toggles ──────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            l.notifSettingsTypesSectionTitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
          ),
        ),
        Card(
          child: Column(
            children: <Widget>[
              for (int i = 0; i < NotificationType.values.length; i++) ...<Widget>[
                _TypeTile(
                  type: NotificationType.values[i],
                  enabled: settings.isTypeEnabled(NotificationType.values[i]),
                  masterEnabled: settings.masterEnabled,
                  isArabic: isArabic,
                ),
                if (i != NotificationType.values.length - 1)
                  const Divider(height: 1, indent: 60),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PermissionBanner extends StatelessWidget {
  const _PermissionBanner({required this.l});
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.40)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.notifications_off_outlined,
              color: AppColors.warning, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l.notifSettingsPermissionBanner,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          TextButton(
            onPressed: () {
              // Deep-link to OS notification settings.
              // app_settings package is not available — show instruction.
              showDialog<void>(
                context: context,
                builder: (BuildContext ctx) => AlertDialog.adaptive(
                  title: Text(l.notifSettingsOpenSettings),
                  content: Text(l.notifSettingsOsInstructions),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(l.ok),
                    ),
                  ],
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.warning,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: Text(l.notifSettingsOpenSettings,
                style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.type,
    required this.enabled,
    required this.masterEnabled,
    required this.isArabic,
  });

  final NotificationType type;
  final bool enabled;
  final bool masterEnabled;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final String label = isArabic ? type.labelAr : type.labelEn;
    return SwitchListTile.adaptive(
      value: enabled,
      onChanged: masterEnabled
          ? (bool v) =>
              context.read<NotificationSettingsCubit>().setType(type, v)
          : null,
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: masterEnabled ? null : Theme.of(context).disabledColor,
            ),
      ),
      secondary: Icon(
        _iconForType(type),
        size: 20,
        color: masterEnabled
            ? AppColors.brand.withValues(alpha: 0.75)
            : Theme.of(context).disabledColor,
      ),
      activeThumbColor: AppColors.brand,
    );
  }

  IconData _iconForType(NotificationType type) => switch (type) {
        NotificationType.invoiceViewed => Icons.visibility_outlined,
        NotificationType.paymentReceived => Icons.payments_outlined,
        NotificationType.overdueAlert => Icons.warning_amber_outlined,
        NotificationType.installmentDue => Icons.event_outlined,
        NotificationType.subscriptionActivated =>
          Icons.workspace_premium_outlined,
        NotificationType.accountHealth => Icons.monitor_heart_outlined,
        NotificationType.invoiceCreated => Icons.receipt_long_outlined,
        NotificationType.overdueDigest => Icons.summarize_outlined,
      };
}
