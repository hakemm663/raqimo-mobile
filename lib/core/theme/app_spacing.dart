import 'package:flutter/widgets.dart';

/// Spacing & radius scale for the Raqimo design system. One source of truth so
/// every screen uses the same rhythm. 4pt base grid.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Default screen edge padding.
  static const EdgeInsets page = EdgeInsets.all(lg);

  /// Minimum touch target per platform accessibility guidance.
  static const double minTouchTarget = 48;
}

/// Corner radii. Pill = fully rounded (chips, avatars).
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double input = 14;
  static const double card = 20;
  static const double sheet = 24;
  static const double pill = 999;

  static const Radius smR = Radius.circular(sm);
  static const Radius mdR = Radius.circular(md);
  static const Radius inputR = Radius.circular(input);
  static const Radius cardR = Radius.circular(card);
  static const Radius sheetR = Radius.circular(sheet);
}

/// The height of the floating bottom bar, given by the app shell to the pages
/// behind it. Absent on pages that have no bar.
class BottomBarInset extends InheritedWidget {
  const BottomBarInset({required this.height, required super.child, super.key});

  final double height;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BottomBarInset>()?.height ??
      MediaQuery.viewPaddingOf(context).bottom;

  /// True for a main tab, false for the same page opened above the bar.
  static bool isTab(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BottomBarInset>() != null;

  @override
  bool updateShouldNotify(BottomBarInset old) => old.height != height;
}

/// Space under the last item of a scrolling page, so that it can always be
/// scrolled clear of the floating bar or the home indicator.
double pageBottomPadding(BuildContext context) =>
    BottomBarInset.of(context) + AppSpacing.xxl;
