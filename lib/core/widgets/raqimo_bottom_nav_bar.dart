import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Premium 4-tab bottom bar (Home/Invoices/Expenses/Profile) with a docked,
/// notched center button for the AI Accountant. The selected tab animates:
/// a brand-tinted pill grows behind it, the icon lifts and scales, and the
/// label fades in — giving the bar a live, tactile feel.
class RaqimoBottomNavBar extends StatelessWidget {
  const RaqimoBottomNavBar(
      {required this.currentIndex, required this.onTap, super.key});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItemData> _items = <_NavItemData>[
    _NavItemData(
        icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
    _NavItemData(
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
        label: 'Invoices'),
    _NavItemData(
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights,
        label: 'Reports'),
    _NavItemData(
        icon: Icons.grid_view_outlined,
        selectedIcon: Icons.grid_view,
        label: 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      height: 70,
      padding: EdgeInsets.zero,
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          // Same blue→emerald wash as the "Total outstanding" banner, so the
          // nav reads as part of the same premium system.
          gradient: LinearGradient(
            colors: <Color>[
              AppColors.brandBlue.withValues(alpha: isDark ? 0.22 : 0.14),
              AppColors.brand.withValues(alpha: isDark ? 0.18 : 0.12),
            ],
          ),
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(color: AppColors.brand.withValues(alpha: 0.22)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
          _AnimatedNavItem(
              data: _items[0],
              selected: currentIndex == 0,
              onTap: () => onTap(0)),
          _AnimatedNavItem(
              data: _items[1],
              selected: currentIndex == 1,
              onTap: () => onTap(1)),
          const SizedBox(width: 56), // reserved for the docked AI notch
          _AnimatedNavItem(
              data: _items[2],
              selected: currentIndex == 2,
              onTap: () => onTap(2)),
          _AnimatedNavItem(
              data: _items[3],
              selected: currentIndex == 3,
              onTap: () => onTap(3)),
          ],
        ),
      ),
    );
  }
}

class _AnimatedNavItem extends StatelessWidget {
  const _AnimatedNavItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color unselected =
        Theme.of(context).textTheme.bodySmall!.color!.withValues(alpha: 0.7);
    final Color color = selected ? AppColors.brand : unselected;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: SizedBox(
          height: 68,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Icon inside a pill that fills with brand tint when selected.
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                padding: EdgeInsets.symmetric(
                    horizontal: selected ? 18 : 10, vertical: 5),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.brand.withValues(alpha: 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 1, end: selected ? 1.12 : 1.0),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  builder: (BuildContext context, double scale, Widget? child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Icon(selected ? data.selectedIcon : data.icon,
                      color: color, size: 23),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                child: Text(data.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _NavItemData(
      {required this.icon, required this.selectedIcon, required this.label});
}
