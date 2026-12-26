import '../../../l10n/app_localizations.dart';
import '../domain/entities/workspace_entities.dart';

/// The name of a role for people.
String roleLabel(AppLocalizations l, WorkRole role) => switch (role) {
      WorkRole.owner => l.roleOwner,
      WorkRole.admin => l.roleAdmin,
      WorkRole.accountant => l.roleAccountant,
      WorkRole.viewer => l.roleViewer,
      WorkRole.sales => l.roleSales,
      WorkRole.courier => l.roleCourier,
      WorkRole.staff => l.roleStaff,
      WorkRole.cashier => l.roleCashier,
    };
