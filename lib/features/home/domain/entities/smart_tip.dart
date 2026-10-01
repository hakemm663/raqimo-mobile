/// Where a tip's action button should take the user. The designer maps these
/// to routes/tabs; [actionArg] carries an optional target id (e.g. a customer).
enum SmartTipAction { none, invoices, customers, expenses, reports }

/// Visual tone the designer can use to colour the tip. Ordered from calm to
/// pressing; it also reflects how the engine ranked the tip.
enum SmartTipTone { positive, info, warning, urgent }

/// One derived, human, action-oriented insight for the Home "smart tips" card.
///
/// Built by `GetSmartTips` from data the Home screen already has (no extra
/// network call). Bilingual copy is baked in (EN + AR) with money already
/// formatted; the presentation layer just renders [message]/[actionLabel] for
/// the active locale and routes on [action] (+ [actionArg]).
class SmartTip {
  final String messageEn;
  final String messageAr;
  final String? actionLabelEn;
  final String? actionLabelAr;
  final SmartTipAction action;

  /// Optional target for the action (e.g. a customerId for a "nudge" tip).
  final String? actionArg;

  final SmartTipTone tone;

  const SmartTip({
    required this.messageEn,
    required this.messageAr,
    this.actionLabelEn,
    this.actionLabelAr,
    this.action = SmartTipAction.none,
    this.actionArg,
    this.tone = SmartTipTone.info,
  });

  String message({required bool isArabic}) => isArabic ? messageAr : messageEn;

  String? actionLabel({required bool isArabic}) =>
      isArabic ? actionLabelAr : actionLabelEn;
}
