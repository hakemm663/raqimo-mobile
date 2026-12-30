import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// The server's category name, in the person's language. One the app does not
/// know is shown as it was sent.
String expenseCategoryLabel(AppLocalizations l, String? category) => switch (category) {
      'Salaries' => l.expenseCatSalaries,
      'Utilities' => l.expenseCatUtilities,
      'Supplies' => l.expenseCatSupplies,
      'Software' => l.expenseCatSoftware,
      'Marketing' => l.expenseCatMarketing,
      'Transport' => l.expenseCatTransport,
      'Maintenance' => l.expenseCatMaintenance,
      // What the app offered before it used the web's names.
      'Office & Supplies' => l.expenseCatOfficeSupplies,
      'Salaries & Payroll' => l.expenseCatSalariesPayroll,
      'Marketing & Ads' => l.expenseCatMarketingAds,
      'Software & Subscriptions' => l.expenseCatSoftwareSubscriptions,
      'Travel & Transportation' => l.expenseCatTravelTransportation,
      'Utilities & Bills' => l.expenseCatUtilitiesBills,
      'Subscription' || 'Subscriptions' => l.expenseCatSubscription,
      'Equipment' => l.expenseCatEquipment,
      'Rent' => l.expenseCatRent,
      'Legal & Professional' => l.expenseCatLegalProfessional,
      null || '' || 'Other' || 'other' => l.expenseCatOther,
      _ => category,
    };

IconData expenseCategoryIcon(String? category) => switch (category) {
      'Supplies' || 'Office & Supplies' => Icons.inventory_2_outlined,
      'Salaries' || 'Salaries & Payroll' => Icons.people_outline_rounded,
      'Marketing' || 'Marketing & Ads' => Icons.campaign_outlined,
      'Software' || 'Subscription' || 'Subscriptions' || 'Software & Subscriptions' => Icons.computer_outlined,
      'Transport' || 'Travel & Transportation' => Icons.directions_car_outlined,
      'Utilities' || 'Utilities & Bills' => Icons.bolt_outlined,
      'Maintenance' || 'Equipment' => Icons.build_outlined,
      'Rent' => Icons.home_outlined,
      'Legal & Professional' => Icons.gavel_outlined,
      _ => Icons.receipt_outlined,
    };
