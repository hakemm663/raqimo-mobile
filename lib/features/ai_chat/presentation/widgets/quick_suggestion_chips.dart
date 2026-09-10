import 'package:flutter/material.dart';

/// Starter prompts shown when the conversation is empty — same idea as
/// the web app's "أوامر سريعة للبدء" grid (analyze this month's profit,
/// which invoices are overdue, log an expense, forecast revenue).
class QuickSuggestionChips extends StatelessWidget {
  const QuickSuggestionChips({required this.onTap, super.key});

  final ValueChanged<String> onTap;

  static const List<String> _suggestions = <String>[
    'Analyze this month\'s profit',
    'Which invoices are overdue?',
    'Draft a WhatsApp reminder for my oldest unpaid invoice',
    'What should I focus on to improve cash flow?',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _suggestions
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
