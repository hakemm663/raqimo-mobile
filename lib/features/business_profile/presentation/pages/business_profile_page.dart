import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/business_profile.dart';
import '../cubit/business_profile_cubit.dart';
import '../cubit/business_profile_state.dart';

/// Business profile & payment details — the mobile mirror of the web app's
/// Settings tab. Edits the same `businesses` record via `PATCH /businesses/:id`,
/// so the logo and fields stay in sync with the web app both ways.
///
/// Owner identity and contact live on the Account screen (Profile & settings);
/// their values are preserved on save.
class BusinessProfilePage extends StatelessWidget {
  const BusinessProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final String businessId = getIt<BusinessContextCubit>().businessId ?? '';
    return BlocProvider<BusinessProfileCubit>(
      create: (_) => getIt<BusinessProfileCubit>()..load(businessId),
      child: _BusinessProfileView(businessId: businessId),
    );
  }
}

class _BusinessProfileView extends StatefulWidget {
  const _BusinessProfileView({required this.businessId});
  final String businessId;

  @override
  State<_BusinessProfileView> createState() => _BusinessProfileViewState();
}

class _BusinessProfileViewState extends State<_BusinessProfileView> {
  final ScrollController _scroll = ScrollController();
  bool _noName = false;
  String? _logo;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _name = TextEditingController();
  final TextEditingController _nameAr = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _taxNumber = TextEditingController();
  final TextEditingController _commercialRegister = TextEditingController();
  final TextEditingController _bankName = TextEditingController();
  final TextEditingController _bankAccountNumber = TextEditingController();
  final TextEditingController _bankIban = TextEditingController();
  final TextEditingController _instapayHandle = TextEditingController();
  final TextEditingController _walletNumber = TextEditingController();

  /// Controllers are seeded from the loaded record exactly once; later saves
  /// re-emit a Ready state but must not stomp on what the user is typing.
  bool _seeded = false;

  @override
  void dispose() {
    _name.dispose();
    _nameAr.dispose();
    _address.dispose();
    _taxNumber.dispose();
    _commercialRegister.dispose();
    _scroll.dispose();
    _bankName.dispose();
    _bankAccountNumber.dispose();
    _bankIban.dispose();
    _instapayHandle.dispose();
    _walletNumber.dispose();
    super.dispose();
  }

  void _seed(BusinessProfile p) {
    _name.text = p.name;
    _nameAr.text = p.nameAr;
    _address.text = p.address;
    _taxNumber.text = p.taxNumber;
    _commercialRegister.text = p.commercialRegister;
    _logo = p.logoUrl;
    _bankName.text = p.bankName;
    _bankAccountNumber.text = p.bankAccountNumber;
    _bankIban.text = p.bankIban;
    _instapayHandle.text = p.instapayHandle;
    _walletNumber.text = p.walletNumber;
  }

  void _save(BuildContext context, BusinessProfile current) {
    FocusScope.of(context).unfocus();
    if (_name.text.trim().isEmpty) {
      setState(() => _noName = true);
      _scroll.animateTo(0, duration: RqMotion.of(context, RqMotion.pageIn), curve: RqMotion.standard);
      return;
    }
    // The owner's details, the currency and the tax have pages of their own: carry their
    // loaded values through so this PATCH doesn't clear them.
    final BusinessProfile edited = BusinessProfile(
      id: current.id,
      name: _name.text.trim(),
      nameAr: _nameAr.text.trim(),
      ownerName: current.ownerName,
      ownerNameAr: current.ownerNameAr,
      taxNumber: _taxNumber.text.trim(),
      commercialRegister: _commercialRegister.text.trim(),
      phone: current.phone,
      email: current.email,
      address: _address.text.trim(),
      defaultCurrency: current.defaultCurrency,
      defaultVatRate: current.defaultVatRate,
      bankName: _bankName.text.trim(),
      bankAccountNumber: _bankAccountNumber.text.trim(),
      bankIban: _bankIban.text.trim(),
      instapayHandle: _instapayHandle.text.trim(),
      walletNumber: _walletNumber.text.trim(),
      logoUrl: current.logoUrl,
    );
    context.read<BusinessProfileCubit>().save(widget.businessId, edited);
  }

  Future<void> _pickAndUploadLogo(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final BusinessProfileCubit cubit = context.read<BusinessProfileCubit>();
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: ImageSource.gallery,
        // The system photo picker (PHPicker on iOS) needs no permission; full
        // metadata does — skip it so iOS never blocks on a limited-access grant.
        requestFullMetadata: false,
      );
    } catch (e) {
      if (context.mounted) RqToast.show(context, l.errorTryAgain, variant: RqToastVariant.error);
      return;
    }
    if (file == null || !context.mounted) return;

    final Uint8List bytes = await file.readAsBytes();
    if (!context.mounted) return;
    const int maxBytes = 5 * 1024 * 1024;
    if (bytes.length > maxBytes) {
      RqToast.show(context, l.bpLogoTooLarge, variant: RqToastVariant.error);
      return;
    }
    final String contentType = _contentTypeFor(file.name, file.mimeType);
    if (contentType.isEmpty) {
      RqToast.show(context, l.bpLogoFormat, variant: RqToastVariant.error);
      return;
    }
    await cubit.uploadLogo(
      widget.businessId,
      fileName: file.name,
      contentType: contentType,
      bytes: bytes,
    );
  }

  /// Maps a picked file to one of the backend's allowed logo types, or '' if
  /// unsupported.
  static String _contentTypeFor(String name, String? mime) {
    final String ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    final String m = (mime ?? '').toLowerCase();
    if (ext == 'png' || m == 'image/png') return 'image/png';
    if (ext == 'jpg' || ext == 'jpeg' || m == 'image/jpeg' || m == 'image/jpg') {
      return 'image/jpeg';
    }
    if (ext == 'webp' || m == 'image/webp') return 'image/webp';
    if (ext == 'svg' || m == 'image/svg+xml') return 'image/svg+xml';
    return '';
  }

  void _listen(BuildContext context, BusinessProfileState state) {
    if (state is! BusinessProfileReady) return;
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (!_seeded) {
      _seeded = true;
      _seed(state.profile);
    }
    final String? error = state.saveError ?? state.logoError;
    if (state.justSaved) RqToast.show(context, l.bpSaved, variant: RqToastVariant.success);
    if (error != null) RqToast.show(context, error, variant: RqToastVariant.error);
    // The new name and logo belong everywhere, not only here.
    if (state.justSaved || state.profile.logoUrl != _logo) unawaited(getIt<BusinessContextCubit>().refresh());
    _logo = state.profile.logoUrl;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocConsumer<BusinessProfileCubit, BusinessProfileState>(
      listener: _listen,
      builder: (BuildContext context, BusinessProfileState state) => Scaffold(
        appBar: RqAppBar(title: l.menuBusinessProfile),
        body: switch (state) {
          BusinessProfileLoading() => const RqSkeletonPage(),
          BusinessProfileLoadFailure(:final String message) => RqErrorState(
              title: message,
              retryLabel: l.retry,
              onRetry: () => context.read<BusinessProfileCubit>().load(widget.businessId),
            ),
          BusinessProfileReady() => _form(context, state),
        },
        bottomNavigationBar: state is BusinessProfileReady
            ? RqActionBar(
                primary: RqButton.primary(
                  label: l.saveChanges,
                  loading: state.saving,
                  onPressed: () => _save(context, state.profile),
                ),
              )
            : null,
      ),
    );
  }

  Widget _form(BuildContext context, BusinessProfileReady state) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    const SizedBox gap = SizedBox(height: AppSpacing.xl);
    return ListView(
      controller: _scroll,
      padding: AppSpacing.page,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: <Widget>[
        _LogoCard(
          logoUrl: state.profile.logoUrl,
          name: state.profile.name,
          busy: state.logoBusy,
          onChange: () => _pickAndUploadLogo(context),
          onRemove: () => context.read<BusinessProfileCubit>().removeLogo(widget.businessId),
        ),
        gap,
        RqGroup.form(title: l.bpBusinessDetails, children: <Widget>[
          RqField(
              controller: _name,
              label: l.authBusinessName,
              errorText: _noName ? l.required : null,
              onChanged: (_) {
                if (_noName) setState(() => _noName = false);
              }),
          RqField(controller: _nameAr, label: l.bpBusinessNameAr, textDirection: TextDirection.rtl),
          RqField(controller: _address, label: l.bpAddress, maxLines: 2),
        ]),
        gap,
        RqGroup.form(title: l.bpTaxRegistration, children: <Widget>[
          RqField(
              controller: _taxNumber,
              label: l.bpTaxNumber,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr),
          RqField(controller: _commercialRegister, label: l.bpCommercialRegister, textDirection: TextDirection.ltr),
        ]),
        gap,
        RqGroup.form(title: l.bpPaymentDetails, children: <Widget>[
          RqField(
              controller: _instapayHandle,
              label: l.bpInstapayHandle,
              prefixIcon: Icons.bolt_rounded,
              textDirection: TextDirection.ltr),
          RqField(
            controller: _walletNumber,
            label: l.bpWalletNumber,
            prefixIcon: Icons.account_balance_wallet_outlined,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
          ),
          RqField(controller: _bankName, label: l.bpBankName, prefixIcon: Icons.account_balance_outlined),
          RqField(
            controller: _bankAccountNumber,
            label: l.bpBankAccountNumber,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
          ),
          RqField(controller: _bankIban, label: l.bpIban, textDirection: TextDirection.ltr),
        ]),
      ],
    );
  }
}

/// The logo as it appears on invoices. Set here or on the website, it is one.
class _LogoCard extends StatelessWidget {
  const _LogoCard({
    required this.logoUrl,
    required this.name,
    required this.busy,
    required this.onChange,
    required this.onRemove,
  });

  final String? logoUrl;
  final String name;
  final bool busy;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String url = logoUrl ?? '';
    const Widget none = Icon(Icons.storefront_rounded, size: 34, color: AppColors.brandBlue);
    return RqCard(
      child: Column(children: <Widget>[
        Container(
          width: 88,
          height: 88,
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // Logos are made for paper: most need a light ground.
            color: url.isEmpty ? AppColors.brandBlue.withValues(alpha: 0.12) : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.sheet),
          ),
          child: busy
              ? const RqSkeleton(height: 88, radius: 24)
              : url.isEmpty
                  ? none
                  : Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: url.toLowerCase().endsWith('.svg')
                          ? SvgPicture.network(url, errorBuilder: (_, __, ___) => none)
                          : Image.network(url,
                              cacheWidth: 384, fit: BoxFit.contain, errorBuilder: (_, __, ___) => none),
                    ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(isolateText(name), style: AppTextStyles.title, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xs),
        Text(l.bpLogoSubtitle, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.md),
        Wrap(alignment: WrapAlignment.center, spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
          RqButton.secondary(
            label: url.isEmpty ? l.bpAddLogo : l.bpChangeLogo,
            icon: Icons.photo_library_outlined,
            size: RqButtonSize.small,
            expand: false,
            onPressed: busy ? null : onChange,
          ),
          if (url.isNotEmpty)
            RqButton.ghost(
              label: l.remove,
              size: RqButtonSize.small,
              expand: false,
              onPressed: busy ? null : onRemove,
            ),
        ]),
      ]),
    );
  }
}
