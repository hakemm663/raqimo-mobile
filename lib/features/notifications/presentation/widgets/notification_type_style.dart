import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// The icon and meaning-colour for a notification type, shared by the inbox
/// rows and the in-app banner so a type always reads the same way.
///
/// Colour follows the Raqimo rule: blue money in, amber late/out, teal
/// waiting, green done.
(IconData, Color) notificationTypeStyle(String? type, [String? route]) => switch (type) {
      'payment_received' => (Icons.payments_outlined, AppColors.positive),
      'invoice_viewed' => (Icons.visibility_outlined, AppColors.brandTeal),
      'invoice_created' => (Icons.receipt_long_outlined, AppColors.brand),
      'overdue_alert' || 'overdue_digest' => (
          Icons.warning_amber_rounded,
          AppColors.warning
        ),
      'installment_due' => (Icons.event_outlined, AppColors.brand),
      'subscription_activated' => (
          Icons.workspace_premium_outlined,
          AppColors.brand
        ),
      'account_health' => (Icons.monitor_heart_outlined, AppColors.brandTeal),
      'payment_link_paid' => (Icons.payments_outlined, AppColors.positive),
      'delivery_failed' => (Icons.local_shipping_outlined, AppColors.warning),
      _ => _routeStyle(route),
    };

/// A type without a style of its own looks like the part of the app it opens.
(IconData, Color) _routeStyle(String? route) => switch (route) {
      'invoices' => (Icons.receipt_long_outlined, AppColors.brand),
      'orders' => (Icons.shopping_bag_outlined, AppColors.brand),
      'deliveries' => (Icons.local_shipping_outlined, AppColors.brandTeal),
      'tasks' || 'projects' => (Icons.task_alt_rounded, AppColors.brandTeal),
      'leave' || 'attendance' => (Icons.event_outlined, AppColors.brandTeal),
      'inventory' || 'products' => (Icons.inventory_2_outlined, AppColors.warning),
      'expenses' || 'budgets' => (Icons.payments_outlined, AppColors.warning),
      'crm' || 'leads' || 'followups' || 'proposals' => (Icons.people_outline_rounded, AppColors.brand),
      'billing' => (Icons.workspace_premium_outlined, AppColors.brand),
      'social' || 'social-publishing' => (Icons.forum_outlined, AppColors.brand),
      _ => (Icons.notifications_none_rounded, AppColors.lightTextSecondary),
    };
