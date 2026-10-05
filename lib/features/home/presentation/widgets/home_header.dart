import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_header.dart';
import '../../../../l10n/app_localizations.dart';

/// The Home screen's pinned header: just the RAQIMO brand lockup (via the
/// shared [RaqimoHeader]) with the theme/language toggles. Stays fixed under
/// the status bar while the page scrolls. The time-based greeting lives in
/// [HomeGreeting] as the first scrollable item, so it scrolls away and frees
/// vertical room as the owner scrolls into their numbers.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const RaqimoHeader();
  }
}

/// The time-based greeting addressed to the signed-in owner by name, plus a
/// business-scoped subtitle. Rendered as the first item of the Home scroll
/// list (not pinned) so it scrolls out of the way. Expects the surrounding
/// list to supply horizontal padding.
class HomeGreeting extends StatelessWidget {
  const HomeGreeting({super.key});

  static String _greeting(AppLocalizations l) {
    final int hour = DateTime.now().hour;
    if (hour < 12) return l.greetingMorning;
    if (hour < 17) return l.greetingAfternoon;
    return l.greetingEvening;
  }

  /// First name from the Supabase account (display_name / full_name), else
  /// the email's local part. Empty when we truly know nothing.
  static String _firstName() {
    final User? user = Supabase.instance.client.auth.currentUser;
    final Map<String, dynamic> meta =
        user?.userMetadata ?? const <String, dynamic>{};
    final String? name =
        (meta['display_name'] as String?) ?? (meta['full_name'] as String?);
    if (name != null && name.trim().isNotEmpty) {
      return name.trim().split(' ').first;
    }
    final String? email = user?.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String name = _firstName();
    final String greeting = _greeting(l);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(
                child: Text(
                  name.isEmpty ? greeting : '$greeting, $name',
                  style: Theme.of(context).textTheme.headlineMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              const Text('👋', style: TextStyle(fontSize: 22)),
            ],
          ),
          const SizedBox(height: 2),
          BlocBuilder<BusinessContextCubit, BusinessContextState>(
            builder: (BuildContext context, BusinessContextState state) {
              final AppLocalizations bl = AppLocalizations.of(context)!;
              final String? businessName =
                  state is BusinessContextLoaded ? state.businessName : null;
              return Text(
                businessName != null && businessName.isNotEmpty
                    ? bl.homeSubtitleBusiness(businessName)
                    : bl.homeSubtitleDefault,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
              );
            },
          ),
        ],
      ),
    );
  }
}
