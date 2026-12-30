import '../../../../l10n/app_localizations.dart';
import '../../domain/channels.dart';

/// Its name, and what it means for the customer.
(String, String) aiModeText(AppLocalizations l, AiMode mode) => switch (mode) {
      AiMode.off => (l.chanAiOff, l.chanAiOffHint),
      AiMode.suggest => (l.chanAiSuggest, l.chanAiSuggestHint),
      AiMode.auto => (l.chanAiAuto, l.chanAiAutoHint),
    };

String troubleText(AppLocalizations l, Channel c) => switch (c.trouble) {
      null => l.chanDisconnected,
      ChannelTrouble.signedOut => l.chanSignedOut,
      ChannelTrouble.permission => l.chanPermission,
      ChannelTrouble.locked => l.chanLocked,
      ChannelTrouble.notRegistered => l.chanNotRegistered,
      ChannelTrouble.other => l.chanTrouble,
    };
