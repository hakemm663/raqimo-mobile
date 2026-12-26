/// The owner/admin home "first cards" by business type (spec §5). Which cards
/// show is decided by the business type AND the modules the business has
/// switched on (as reported by GET /workspace/context). This is a pure domain
/// mapping — no Flutter, no business logic beyond selection.
///
/// Each card names the module it needs; a card is hidden when the context says
/// that module is off, so the owner never sees a card they can't open.
enum HomeCard {
  todaysSales('todays_sales', 'pos'),
  openShift('open_shift', 'pos'),
  lowStock('low_stock', 'inventory'),
  ordersToPrepare('orders_to_prepare', 'orders'),
  newOrders('new_orders', 'orders'),
  deliveriesOnRoad('deliveries_on_road', 'deliveries'),
  ordersInProgress('orders_in_progress', 'orders'),
  depositsDue('deposits_due', 'invoices'),
  deliveries('deliveries', 'deliveries'),
  dealsToFollowUp('deals_to_follow_up', 'crm'),
  projectsAtRisk('projects_at_risk', 'projects'),
  proposalsWaiting('proposals_waiting', 'proposals'),
  deals('deals', 'crm'),
  invoices('invoices', 'invoices'),
  tasks('tasks', 'tasks');

  const HomeCard(this.key, this.requiredModule);

  /// Stable identifier for routing/analytics/UI selection.
  final String key;

  /// Module from /workspace/context that must be enabled for this card.
  final String requiredModule;
}

/// Ordered, de-duplicated home cards for a business [type], filtered by the
/// enabled [modules]. When [modules] is empty (context not loaded yet) the
/// type's full default set is returned so the home isn't blank on first paint.
/// No card ever appears twice.
List<HomeCard> homeCardsFor(String? type, {Set<String> modules = const <String>{}}) {
  final List<HomeCard> base = switch (type) {
    'retail' || 'pharmacy' || 'restaurant' => <HomeCard>[
        HomeCard.todaysSales,
        HomeCard.openShift,
        HomeCard.lowStock,
        HomeCard.ordersToPrepare,
      ],
    'ecommerce' => <HomeCard>[
        HomeCard.newOrders,
        HomeCard.deliveriesOnRoad,
        HomeCard.lowStock,
      ],
    'furniture' => <HomeCard>[
        HomeCard.ordersInProgress,
        HomeCard.depositsDue,
        HomeCard.deliveries,
      ],
    'agency' || 'services' || 'freelancer' => <HomeCard>[
        HomeCard.dealsToFollowUp,
        HomeCard.projectsAtRisk,
        HomeCard.proposalsWaiting,
      ],
    _ => <HomeCard>[HomeCard.deals, HomeCard.invoices, HomeCard.tasks],
  };

  final Set<HomeCard> seen = <HomeCard>{};
  return base.where((HomeCard c) {
    if (!seen.add(c)) return false; // never the same card twice
    if (modules.isEmpty) return true; // context not loaded yet
    return modules.contains(c.requiredModule);
  }).toList(growable: false);
}
