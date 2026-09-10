import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// 4-tab bottom bar (Home/Invoices/Expenses/Profile) with a docked,
/// notched center button for the AI Accountant — Scaffold's standard
/// centerDocked FAB pattern, not a hand-rolled Stack.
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
        icon: Icons.receipt_outlined,
        selectedIcon: Icons.receipt,
        label: 'Expenses'),
    _NavItemData(
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _navItem(context, 0),
          _navItem(context, 1),
          const SizedBox(width: 48), // reserved for the notch
          _navItem(context, 2),
          _navItem(context, 3),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, int index) {
    final _NavItemData data = _items[index];
    final bool selected = index == currentIndex;
    final Color color = selected
        ? AppColors.brand
        : Theme.of(context).textTheme.bodySmall!.color!;
    return InkWell(
      onTap: () => onTap(index),
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(selected ? data.selectedIcon : data.icon,
                color: color, size: 24),
            const SizedBox(height: 2),
            Text(data.label, style: TextStyle(color: color, fontSize: 11)),
          ],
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
