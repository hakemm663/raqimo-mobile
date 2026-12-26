import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/settings/local_settings_store.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/usecases/notifications_usecases.dart';
import '../cubit/notifications_cubit.dart';

/// Asks for notification permission ONCE, shortly after sign-in, with one line
/// of why — not a bare OS prompt at launch. A small [RqSheet]; the OS dialog
/// only appears if the person taps "Turn on alerts".
///
/// The lead calls this after the first sign-in (e.g. once the home shell is
/// shown). It is a no-op after it has run once, or when the OS already granted
/// permission.
Future<void> askPushPermissionOnce(BuildContext context) async {
  if (!getIt.isRegistered<IsPushAllowed>()) return;
  final LocalSettingsStore store = getIt<LocalSettingsStore>();
  if (store.pushPermissionAsked) return;
  final NotificationsCubit cubit = getIt<NotificationsCubit>();
  if ((await getIt<IsPushAllowed>()(const NoParams())).getOrElse((_) => false)) return;
  if (!context.mounted) return;

  final AppLocalizations l = AppLocalizations.of(context)!;
  await RqSheet.show<void>(
    context: context,
    title: l.pushPermissionTitle,
    builder: (BuildContext ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          liveRegion: true,
          child: Text(
            l.pushPermissionBody,
            style: Theme.of(ctx).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        RqButton.primary(
          label: l.pushPermissionAllow,
          icon: Icons.notifications_active_outlined,
          onPressed: () async {
            Navigator.of(ctx).pop();
            await cubit.requestPermission();
            await store.setPushPermissionAsked(true);
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        RqButton(
          label: l.pushPermissionLater,
          variant: RqButtonVariant.ghost,
          onPressed: () {
            Navigator.of(ctx).pop();
            store.setPushPermissionAsked(true);
          },
        ),
      ],
    ),
  );
}
