import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Starter prompts shown when the conversation is empty.
///
/// Strings are fully localized (EN + AR). In Arabic locale the chips send
/// Arabic text, which the backend auto-detects and uses to reply in Arabic.
class QuickSuggestionChips extends StatelessWidget {
  const QuickSuggestionChips({required this.onTap, super.key});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<String> suggestions = <String>[
      l.aiChatSuggestion1,
      l.aiChatSuggestion2,
      l.aiChatSuggestion3,
      l.aiChatSuggestion4,
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: suggestions
          .map(
            (String s) => ActionChip(
              label: Text(s),
              onPressed: () => onTap(s),
            ),
          )
          .toList(growable: false),
    );
  }
}
