import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_bottom_nav_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../billing/presentation/pages/subscription_page.dart';
import '../../../business_profile/presentation/pages/business_profile_page.dart';
import '../../../customers/presentation/pages/customers_list_page.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../products/presentation/pages/products_page.dart';

/// The "More" hub — a launcher for the destinations that don't warrant a
/// permanent bottom-nav slot: Expenses, Customers, Products, Team, Billing,
/// and Settings. Working items push their page; roadmap items show a "Soon"
/// tag so the product's direction is visible.
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              16, 12, 16, RaqimoBottomNavBar.listClearance(context)),
          children: <Widget>[
            Text(l.moreTitle,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 2),
            Text(
              l.moreSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
            ),
            const SizedBox(height: 20),
            _MoreGroup(
              title: l.sectionManage,
              items: <Widget>[
                _MoreTile(
                  icon: Icons.receipt_outlined,
                  color: AppColors.negative,
                  label: l.menuExpenses,
                  subtitle: l.menuExpensesSubtitle,
                  onTap: () => _push(context, const ExpensesPage()),
                ),
                _MoreTile(
                  icon: Icons.people_outline,
                  color: AppColors.brandBlue,
                  label: l.menuCustomers,
                  subtitle: l.menuCustomersSubtitle,
                  onTap: () => _push(context, const CustomersListPage()),
                ),
                _MoreTile(
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.brand,
                  label: l.menuProducts,
                  subtitle: l.menuProductsSubtitle,
                  onTap: () => _push(context, const ProductsPage()),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _MoreGroup(
              title: l.sectionBusiness,
              items: <Widget>[
                _MoreTile(
                  icon: Icons.storefront_outlined,
                  color: AppColors.brand,
                  label: l.menuBusinessProfile,
                  subtitle: l.menuBusinessProfileSubtitle,
                  onTap: () => _push(context, const BusinessProfilePage()),
                ),
                _MoreTile(
                  icon: Icons.workspace_premium_outlined,
                  color: AppColors.warning,
                  label: l.menuSubscription,
                  subtitle: l.menuSubscriptionSubtitle,
                  onTap: () => _push(context, const SubscriptionPage()),
                ),
                _MoreTile(
                  icon: Icons.group_add_outlined,
                  color: AppColors.info,
                  label: l.menuTeam,
                  subtitle: l.menuTeamSubtitle,
                  soon: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _MoreGroup(
              title: l.sectionAccount,
              items: <Widget>[
                _MoreTile(
                  icon: Icons.person_outline,
                  color: AppColors.brand,
                  label: l.menuProfileSettings,
                  subtitle: l.menuProfileSettingsSubtitle,
                  // go_router route (not imperative push) so sign-out's redirect
                  // can replace the stack cleanly — see ProfilePage._confirmSignOut.
                  onTap: () => context.push('/profile'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _MoreGroup extends StatelessWidget {
  const _MoreGroup({required this.title, required this.items});
  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
          ),
        ),
        Card(
          child: Column(
            children: <Widget>[
              for (int i = 0; i < items.length; i++) ...<Widget>[
                items[i],
                if (i != items.length - 1) const Divider(height: 1, indent: 60),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.subtitle,
    this.onTap,
    this.soon = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String subtitle;
  final VoidCallback? onTap;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ListTile(
      onTap: soon ? null : onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: soon
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(l.soon,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning)),
            )
          : const Icon(Icons.chevron_right, size: 20),
    );
  }
}
