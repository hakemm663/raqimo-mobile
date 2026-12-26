import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/constants/currencies.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../business_profile/domain/entities/business_profile.dart';
import '../../../business_profile/presentation/cubit/business_profile_cubit.dart';
import '../../../business_profile/presentation/cubit/business_profile_state.dart';

/// The currency and VAT that new invoices, orders and reports start with.
class CurrencyPage extends StatelessWidget {
  const CurrencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String id = getIt<BusinessContextCubit>().businessId ?? '';
    return BlocProvider<BusinessProfileCubit>(
      create: (_) => getIt<BusinessProfileCubit>()..load(id),
      child: _CurrencyView(businessId: id),
    );
  }
}

class _CurrencyView extends StatefulWidget {
  const _CurrencyView({required this.businessId});
  final String businessId;

  @override
  State<_CurrencyView> createState() => _CurrencyViewState();
}

class _CurrencyViewState extends State<_CurrencyView> {
  final TextEditingController _vat = TextEditingController();
  String? _currency;

  static const List<double> _usual = <double>[0, 5, 14, 15];

  @override
  void dispose() {
    _vat.dispose();
    super.dispose();
  }

  static String _plain(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

  double? get _rate {
    final double? v = numberOf(_vat);
    return v == null || v < 0 || v > 100 ? null : v;
  }

  void _listen(BuildContext context, BusinessProfileState state) {
    if (state is! BusinessProfileReady) return;
    if (_currency == null) {
      _vat.text = _plain(state.profile.defaultVatRate);
      setState(() => _currency = state.profile.defaultCurrency);
    }
    if (state.justSaved) {
      RqToast.show(context, AppLocalizations.of(context)!.settingsSaved, variant: RqToastVariant.success);
      unawaited(getIt<BusinessContextCubit>().refresh());
    }
    if (state.saveError != null) RqToast.show(context, state.saveError!, variant: RqToastVariant.error);
  }

  static const Map<String, String> _sign = <String, String>{
    'EGP': 'E£',
    'USD': r'$',
    'SAR': 'SR',
    'AED': 'Dh',
    'EUR': '€',
  };

  static String _name(AppLocalizations l, String code) => switch (code) {
        'EGP' => l.curEGP,
        'USD' => l.curUSD,
        'SAR' => l.curSAR,
        'AED' => l.curAED,
        'EUR' => l.curEUR,
        _ => code,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocConsumer<BusinessProfileCubit, BusinessProfileState>(
      listener: _listen,
      builder: (BuildContext context, BusinessProfileState state) {
        final BusinessProfile? now = state is BusinessProfileReady ? state.profile : null;
        final double? rate = _rate;
        final bool changed =
            now != null && rate != null && (rate != now.defaultVatRate || _currency != now.defaultCurrency);
        return Scaffold(
          appBar: RqAppBar(title: l.settingsCurrency),
          body: switch (state) {
            BusinessProfileLoading() => const RqSkeletonPage(),
            BusinessProfileLoadFailure(:final String message) => RqErrorState(
                title: message,
                retryLabel: l.retry,
                onRetry: () => context.read<BusinessProfileCubit>().load(widget.businessId),
              ),
            BusinessProfileReady() => ListView(
                padding: AppSpacing.page,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                children: <Widget>[
                  RqGroup(title: l.bpDefaultCurrency, hint: l.currencyIntro, children: <Widget>[
                    for (final String code in kSupportedCurrencies)
                      Semantics(
                        selected: code == _currency,
                        child: RqListRow(
                          leading: RqIconTile(
                            initials: _sign[code] ?? code,
                            color: code == _currency ? AppColors.brandBlue : AppColors.darkTextSecondary,
                          ),
                          title: _name(l, code),
                          subtitle: code,
                          showChevron: false,
                          trailing: Icon(
                            code == _currency ? Icons.check_circle_rounded : Icons.circle_outlined,
                            color: code == _currency ? AppColors.brandBlue : Theme.of(context).dividerColor,
                          ),
                          onTap: () => setState(() => _currency = code),
                        ),
                      ),
                  ]),
                  const SizedBox(height: AppSpacing.xl),
                  RqGroup.form(title: l.bpDefaultVatRate, hint: l.vatHint, children: <Widget>[
                    RqField(
                      controller: _vat,
                      label: l.bpDefaultVatRate,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: numberInput(),
                      textDirection: TextDirection.ltr,
                      errorText: rate == null ? l.vatRangeError : null,
                      onChanged: (_) => setState(() {}),
                    ),
                    Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
                      for (final double v in _usual)
                        RqChip(
                          label: v == 0 ? l.vatNone : isolateText('${_plain(v)}%'),
                          selected: rate == v,
                          onTap: () => setState(() => _vat.text = _plain(v)),
                        ),
                    ]),
                  ]),
                ],
              ),
          },
          bottomNavigationBar: state is BusinessProfileReady
              ? RqActionBar(
                  primary: RqButton.primary(
                    label: l.saveChanges,
                    loading: state.saving,
                    onPressed: !changed
                        ? null
                        : () {
                            FocusScope.of(context).unfocus();
                            context.read<BusinessProfileCubit>().save(
                                  widget.businessId,
                                  state.profile.copyWith(defaultCurrency: _currency, defaultVatRate: rate),
                                );
                          },
                  ),
                )
              : null,
        );
      },
    );
  }
}
