import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/push/push_service.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/notification_settings.dart';
import '../cubit/notification_settings_cubit.dart';
import '../cubit/notification_settings_state.dart';
import '../widgets/notification_type_style.dart';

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
      appBar: RqAppBar(title: l.notifSettingsTitle),
      body: BlocBuilder<NotificationSettingsCubit, NotificationSettingsState>(
        builder: (BuildContext context, NotificationSettingsState state) => switch (state) {
          NotificationSettingsInitial() || NotificationSettingsLoading() => const RqSkeletonPage(),
          NotificationSettingsError() => RqErrorState(
              title: l.errorTryAgain,
              retryLabel: l.retry,
              onRetry: context.read<NotificationSettingsCubit>().load,
            ),
          NotificationSettingsLoaded(:final NotificationSettings settings) => _LoadedBody(settings: settings),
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
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final NotificationSettingsCubit cubit = context.read<NotificationSettingsCubit>();
    final bool local = getIt.isRegistered<PushService>() && getIt<PushService>().alertsAreLocal;
    final bool on = settings.masterEnabled;
    return ListView(
      padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
      children: <Widget>[
        if (!settings.osPermissionGranted) ...<Widget>[
          RqCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              Row(children: <Widget>[
                const RqIconTile(icon: Icons.notifications_off_outlined, color: AppColors.warning),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(l.notifSettingsPermissionBanner, style: AppTextStyles.body)),
              ]),
              const SizedBox(height: AppSpacing.md),
              // geolocator is in the app already and opens the phone's settings.
              RqButton.secondary(label: l.notifSettingsOpenSettings, onPressed: Geolocator.openAppSettings),
            ]),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        RqGroup(
          title: l.notificationsTitle,
          hint: local ? '${l.notifIphoneNote} ${l.notifNoIphonePush}' : null,
          children: <Widget>[
            _Toggle(
              icon: Icons.notifications_outlined,
              color: AppColors.brandBlue,
              title: l.notifSettingsMasterLabel,
              subtitle: l.notifSettingsMasterSubtitle,
              value: on,
              onChanged: cubit.setMaster,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        RqGroup(title: l.notifSettingsTypesSectionTitle, children: <Widget>[
          for (final NotificationType t in NotificationType.values)
            _Toggle(
              icon: notificationTypeStyle(t.value).$1,
              color: notificationTypeStyle(t.value).$2,
              title: ar ? t.labelAr : t.labelEn,
              value: on && settings.isTypeEnabled(t),
              onChanged: on ? (bool v) => cubit.setType(t, v) : null,
            ),
        ]),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: RqListRow(
          leading: RqIconTile(icon: icon, color: color),
          title: title,
          subtitle: subtitle,
          showChevron: false,
          trailing: Switch.adaptive(value: value, activeTrackColor: AppColors.positive, onChanged: onChanged),
          onTap: onChanged == null ? null : () => onChanged!(!value),
        ),
      );
}
