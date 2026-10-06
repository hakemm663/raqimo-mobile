import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.selectedIcon,
  });
  final IconData icon;
  final IconData selectedIcon;
}

/// Instagram-style floating pill nav bar, painted with the brand
/// blue→emerald hero gradient (same mix as the Net Profit / outstanding
/// banners) and frosted so page content scrolls visibly behind it.
///
/// Five slots: Home · Invoices · AI (centre) · Reports · More. The AI slot
/// sits inside the pill like every other icon and fires [onAiTap] instead of
/// switching a branch, so it stays an action rather than a persistent tab.
class RaqimoBottomNavBar extends StatelessWidget {
  const RaqimoBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.onAiTap,
    super.key,
  });

  /// Index into the four branch tabs (Home, Invoices, Reports, More).
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAiTap;

  // ── FAB clearance ────────────────────────────────────────────────────────
  // The pill is 62 px tall with an 8 px bottom margin from SafeArea edge = 70 px
  // total above the device's bottom safe area.  Every nested Scaffold that
  // renders a FAB inside AppShell (extendBody: true) must lift the FAB by
  // [safeArea + kNavPillTotalHeight] so it floats visibly above the pill.
  static const double kNavPillTotalHeight = 70.0;

  /// The TRUE device bottom safe-area inset in logical pixels, read straight
  /// from the FlutterView. We must NOT use `MediaQuery.viewPaddingOf` here:
  /// inside AppShell's nested body that value is consumed down to ~0, which is
  /// why the FAB used to sit ON the pill. `View.of` can't be zeroed by an
  /// ancestor, so this is reliable on notched iPhones and Android gesture nav.
  static double _deviceBottomInset(BuildContext context) =>
      MediaQueryData.fromView(View.of(context)).padding.bottom;

  /// Padding to apply to a [FloatingActionButton] so it clears the nav pill on
  /// every device, with a 16 px breathing gap above the pill.
  static EdgeInsets fabPadding(BuildContext context) => EdgeInsets.only(
        bottom: _deviceBottomInset(context) + kNavPillTotalHeight + 16,
      );

  /// Extra bottom space that scrollable content must add so the LAST item
  /// clears the floating nav pill with a comfortable gap.
  static double listClearance(BuildContext context) =>
      _deviceBottomInset(context) + kNavPillTotalHeight + 24;

  static const _NavItemData _home =
      _NavItemData(icon: Icons.home_outlined, selectedIcon: Icons.home);
  static const _NavItemData _invoices = _NavItemData(
      icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long);
  static const _NavItemData _reports =
      _NavItemData(icon: Icons.insights_outlined, selectedIcon: Icons.insights);
  static const _NavItemData _more = _NavItemData(
      icon: Icons.grid_view_outlined, selectedIcon: Icons.grid_view);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              height: 62,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    AppColors.heroGradient[0].withValues(alpha: 0.38),
                    AppColors.heroGradient[1].withValues(alpha: 0.38),
                    AppColors.heroGradient[2].withValues(alpha: 0.38),
                  ],
                ),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18),
                  width: 1,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.brandBlue.withValues(alpha: 0.30),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _NavItem(
                      data: _home,
                      selected: currentIndex == 0,
                      onTap: () => onTap(0),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      data: _invoices,
                      selected: currentIndex == 1,
                      onTap: () => onTap(1),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      data: const _NavItemData(
                        icon: Icons.auto_awesome_outlined,
                        selectedIcon: Icons.auto_awesome,
                      ),
                      selected: false,
                      onTap: onAiTap,
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      data: _reports,
                      selected: currentIndex == 2,
                      onTap: () => onTap(2),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      data: _more,
                      selected: currentIndex == 3,
                      onTap: () => onTap(3),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.22)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(
            selected ? data.selectedIcon : data.icon,
            color:
                selected ? Colors.white : Colors.white.withValues(alpha: 0.72),
            size: 24,
          ),
        ),
      ),
    );
  }
}
