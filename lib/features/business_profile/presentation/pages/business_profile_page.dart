import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/constants/currencies.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/business_profile.dart';
import '../cubit/business_profile_cubit.dart';
import '../cubit/business_profile_state.dart';
import '../../../../core/widgets/raqimo_bottom_nav_bar.dart';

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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _name = TextEditingController();
  final TextEditingController _nameAr = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _taxNumber = TextEditingController();
  final TextEditingController _commercialRegister = TextEditingController();
  final TextEditingController _vatRate = TextEditingController();
  final TextEditingController _bankName = TextEditingController();
  final TextEditingController _bankAccountNumber = TextEditingController();
  final TextEditingController _bankIban = TextEditingController();
  final TextEditingController _instapayHandle = TextEditingController();
  final TextEditingController _walletNumber = TextEditingController();

  String _currency = kSupportedCurrencies.first;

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
    _vatRate.dispose();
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
    _vatRate.text = _formatVat(p.defaultVatRate);
    _bankName.text = p.bankName;
    _bankAccountNumber.text = p.bankAccountNumber;
    _bankIban.text = p.bankIban;
    _instapayHandle.text = p.instapayHandle;
    _walletNumber.text = p.walletNumber;
    _currency = kSupportedCurrencies.contains(p.defaultCurrency)
        ? p.defaultCurrency
        : kSupportedCurrencies.first;
  }

  static String _formatVat(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  void _save(BuildContext context, BusinessProfile current) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    // Owner identity and contact are edited on the Account screen — carry their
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
      defaultCurrency: _currency,
      defaultVatRate: double.tryParse(_vatRate.text.trim()) ?? 0,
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
      if (context.mounted) AppSnackbar.error(context, l.bpGalleryError(e.toString()));
      return;
    }
    if (file == null || !context.mounted) return;

    final Uint8List bytes = await file.readAsBytes();
    if (!context.mounted) return;
    const int maxBytes = 5 * 1024 * 1024;
    if (bytes.length > maxBytes) {
      AppSnackbar.error(context, l.bpLogoTooLarge);
      return;
    }
    final String contentType = _contentTypeFor(file.name, file.mimeType);
    if (contentType.isEmpty) {
      AppSnackbar.error(context, l.bpLogoFormat);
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
    final String ext =
        name.contains('.') ? name.split('.').last.toLowerCase() : '';
    final String m = (mime ?? '').toLowerCase();
    if (ext == 'png' || m == 'image/png') return 'image/png';
    if (ext == 'jpg' ||
        ext == 'jpeg' ||
        m == 'image/jpeg' ||
        m == 'image/jpg') {
      return 'image/jpeg';
    }
    if (ext == 'webp' || m == 'image/webp') return 'image/webp';
    if (ext == 'svg' || m == 'image/svg+xml') return 'image/svg+xml';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RaqimoAppBar(title: l.menuBusinessProfile),
      body: SafeArea(
        child: BlocConsumer<BusinessProfileCubit, BusinessProfileState>(
          listener: (BuildContext context, BusinessProfileState state) {
            if (state is BusinessProfileReady && !_seeded) {
              setState(() => _seed(state.profile));
              _seeded = true;
            }
            if (state is BusinessProfileReady && state.justSaved) {
              AppSnackbar.success(context, l.bpSaved);
            }
            if (state is BusinessProfileReady && state.saveError != null) {
              AppSnackbar.error(context, state.saveError!);
            }
            if (state is BusinessProfileReady && state.logoError != null) {
              AppSnackbar.error(context, state.logoError!);
            }
          },
          builder: (BuildContext context, BusinessProfileState state) {
            return switch (state) {
              BusinessProfileLoading() =>
                const Center(child: CircularProgressIndicator()),
              BusinessProfileLoadFailure(:final String message) =>
                _LoadError(message: message, businessId: widget.businessId),
              BusinessProfileReady() => _form(context, state),
            };
          },
        ),
      ),
    );
  }

  Widget _form(BuildContext context, BusinessProfileReady state) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final BusinessProfile profile = state.profile;
    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, RaqimoBottomNavBar.listClearance(context)),
        children: <Widget>[
          SectionCard(
            title: l.bpBusinessDetails,
            icon: Icons.storefront_outlined,
            children: <Widget>[
              _LogoRow(
                logoUrl: profile.logoUrl,
                busy: state.logoBusy,
                onChange: () => _pickAndUploadLogo(context),
                onRemove: () => context
                    .read<BusinessProfileCubit>()
                    .removeLogo(widget.businessId),
              ),
              const SizedBox(height: 16),
              _field(context, _name, l.authBusinessName, requiredField: true),
              _field(context, _nameAr, l.bpBusinessNameAr,
                  textDirection: TextDirection.rtl),
              _field(context, _address, l.bpAddress, maxLines: 2),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l.bpTaxRegistration,
            icon: Icons.receipt_long_outlined,
            children: <Widget>[
              _field(context, _taxNumber, l.bpTaxNumber,
                  keyboardType: TextInputType.number),
              _field(context, _commercialRegister, l.bpCommercialRegister),
              _currencyDropdown(context),
              _field(
                context,
                _vatRate,
                l.bpDefaultVatRate,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                validator: (String? v) {
                  final String s = (v ?? '').trim();
                  if (s.isEmpty) return null;
                  final double? n = double.tryParse(s);
                  if (n == null || n < 0 || n > 100) return l.vatRangeError;
                  return null;
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l.bpPaymentDetails,
            icon: Icons.account_balance_outlined,
            children: <Widget>[
              _field(context, _bankName, l.bpBankName),
              _field(context, _bankAccountNumber, l.bpBankAccountNumber,
                  keyboardType: TextInputType.number),
              _field(context, _bankIban, l.bpIban,
                  textCapitalization: TextCapitalization.characters),
              _field(context, _instapayHandle, l.bpInstapayHandle),
              _field(context, _walletNumber, l.bpWalletNumber,
                  keyboardType: TextInputType.phone),
            ],
          ),
          const SizedBox(height: 24),
          GradientButton(
            onPressed: state.saving ? null : () => _save(context, profile),
            label: l.saveChanges,
            loading: state.saving,
          ),
        ],
      ),
    );
  }

  Widget _currencyDropdown(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        initialValue: _currency,
        decoration: InputDecoration(
          labelText: l.bpDefaultCurrency,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        items: <DropdownMenuItem<String>>[
          for (final String code in kSupportedCurrencies)
            DropdownMenuItem<String>(
              value: code,
              child: Text(kCurrencyLabels[code] ?? code),
            ),
        ],
        onChanged: (String? value) {
          if (value != null) setState(() => _currency = value);
        },
      ),
    );
  }

  Widget _field(
    BuildContext context,
    TextEditingController controller,
    String label, {
    bool requiredField = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
    TextDirection? textDirection,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        textDirection: textDirection,
        inputFormatters: inputFormatters,
        validator: validator ??
            (requiredField
                ? (String? v) =>
                    (v == null || v.trim().isEmpty) ? l.required : null
                : null),
        decoration: InputDecoration(
          labelText: requiredField ? '$label *' : label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

/// Logo preview + change/remove controls. The preview reads the served public
/// URL, so a logo set from the web app appears here and vice-versa.
class _LogoRow extends StatelessWidget {
  const _LogoRow({
    required this.logoUrl,
    required this.busy,
    required this.onChange,
    required this.onRemove,
  });

  final String? logoUrl;
  final bool busy;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool hasLogo = logoUrl != null && logoUrl!.isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _preview(context, hasLogo),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l.bpLogoTitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(l.bpLogoSubtitle,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                children: <Widget>[
                  TextButton.icon(
                    onPressed: busy ? null : onChange,
                    icon: const Icon(Icons.upload_outlined, size: 18),
                    label: Text(hasLogo ? l.bpChangeLogo : l.bpAddLogo),
                  ),
                  if (hasLogo)
                    TextButton.icon(
                      onPressed: busy ? null : onRemove,
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.negative),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(l.remove),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _preview(BuildContext context, bool hasLogo) {
    return Container(
      width: 64,
      height: 64,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.25)),
      ),
      child: busy
          ? const Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : hasLogo
              ? _logoImage(logoUrl!)
              : const Icon(Icons.image_outlined, color: AppColors.brand),
    );
  }

  Widget _logoImage(String url) {
    const Widget fallback =
        Icon(Icons.broken_image_outlined, color: AppColors.brand);
    if (url.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.businessId});
  final String message;
  final String businessId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.error_outline,
                size: 40, color: AppColors.negative),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () =>
                  context.read<BusinessProfileCubit>().load(businessId),
              icon: const Icon(Icons.refresh),
              label: Text(l.retry),
            ),
          ],
        ),
      ),
    );
  }
}
