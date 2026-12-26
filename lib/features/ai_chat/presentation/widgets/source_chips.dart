import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/citation.dart';

/// Small chips for each source citation.
/// Each chip meets the 48 dp touch target, has a pressed state and
/// a semantic label for screen readers.
class SourceChips extends StatelessWidget {
  const SourceChips({required this.citations, this.onTap, super.key});

  final List<Citation> citations;
  final void Function(Citation)? onTap;

  @override
  Widget build(BuildContext context) {
    if (citations.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 8),
        Text(l.aiSourcesLabel,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: citations
              .map((Citation c) => _SourceChip(
                    citation: c,
                    tappable: onTap != null && c.href.isNotEmpty,
                    onTap: onTap != null ? () => onTap!(c) : null,
                  ))
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({
    required this.citation,
    required this.tappable,
    this.onTap,
  });

  final Citation citation;
  final bool tappable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: citation.title,
      button: tappable,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: AppColors.brandTeal.withValues(alpha: 0.15),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.brandTeal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.brandTeal
                      .withValues(alpha: tappable ? 0.35 : 0.2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.link_outlined,
                    size: 13,
                    color: AppColors.brandTeal
                        .withValues(alpha: tappable ? 1 : 0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    citation.title,
                    style: TextStyle(
                      fontSize: 13,
                      color: tappable
                          ? AppColors.brandTeal
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to 3 follow-up question chips. Wraps — never cuts words.
/// 48 dp touch area, pressed state, semantic button label.
class SuggestionChipsBar extends StatelessWidget {
  const SuggestionChipsBar({
    required this.suggestions,
    required this.onTap,
    super.key,
  });

  final List<String> suggestions;
  final void Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: suggestions
              .map((String s) => _SuggestionChip(label: s, onTap: onTap))
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.label, required this.onTap});
  final String label;
  final void Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTap(label),
          borderRadius: BorderRadius.circular(20),
          splashColor: theme.colorScheme.primary.withValues(alpha: 0.1),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.brandTeal.withValues(alpha: 0.35),
                ),
              ),
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
