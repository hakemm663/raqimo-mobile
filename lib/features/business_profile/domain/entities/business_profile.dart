import 'package:equatable/equatable.dart';

/// The full business profile + payment details, mirroring the web app's
/// Settings tab so the same record is edited from web and mobile.
///
/// Read from `GET /businesses/:id` (snake_case DB columns) and written via
/// `PATCH /businesses/:id` (camelCase DTO — see [toUpdatePayload]).
class BusinessProfile extends Equatable {
  const BusinessProfile({
    required this.id,
    this.name = '',
    this.nameAr = '',
    this.ownerName = '',
    this.ownerNameAr = '',
    this.taxNumber = '',
    this.commercialRegister = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.defaultCurrency = 'EGP',
    this.defaultVatRate = 0,
    this.bankName = '',
    this.bankAccountNumber = '',
    this.bankIban = '',
    this.instapayHandle = '',
    this.walletNumber = '',
    this.logoUrl,
  });

  final String id;
  final String name;
  final String nameAr;
  final String ownerName;
  final String ownerNameAr;
  final String taxNumber;
  final String commercialRegister;
  final String phone;
  final String email;
  final String address;
  final String defaultCurrency;
  final double defaultVatRate;
  final String bankName;
  final String bankAccountNumber;
  final String bankIban;
  final String instapayHandle;
  final String walletNumber;
  final String? logoUrl;

  BusinessProfile copyWith(
          {String? logoUrl, bool clearLogo = false, String? defaultCurrency, double? defaultVatRate}) =>
      BusinessProfile(
        id: id,
        name: name,
        nameAr: nameAr,
        ownerName: ownerName,
        ownerNameAr: ownerNameAr,
        taxNumber: taxNumber,
        commercialRegister: commercialRegister,
        phone: phone,
        email: email,
        address: address,
        defaultCurrency: defaultCurrency ?? this.defaultCurrency,
        defaultVatRate: defaultVatRate ?? this.defaultVatRate,
        bankName: bankName,
        bankAccountNumber: bankAccountNumber,
        bankIban: bankIban,
        instapayHandle: instapayHandle,
        walletNumber: walletNumber,
        logoUrl: clearLogo ? null : (logoUrl ?? this.logoUrl),
      );

  static String _str(dynamic v) => v == null ? '' : v.toString();

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    double vat = 0;
    final dynamic rawVat = json['default_vat_rate'] ?? json['defaultVatRate'];
    if (rawVat is num) vat = rawVat.toDouble();
    if (rawVat is String) vat = double.tryParse(rawVat) ?? 0;
    return BusinessProfile(
      id: _str(json['id']),
      name: _str(json['name']),
      nameAr: _str(json['name_ar'] ?? json['nameAr']),
      ownerName: _str(json['owner_name'] ?? json['ownerName']),
      ownerNameAr: _str(json['owner_name_ar'] ?? json['ownerNameAr']),
      taxNumber: _str(json['tax_number'] ?? json['taxNumber']),
      commercialRegister: _str(json['commercial_register'] ?? json['commercialRegister']),
      phone: _str(json['phone']),
      email: _str(json['email']),
      address: _str(json['address']),
      defaultCurrency: _str(json['default_currency'] ?? json['defaultCurrency']).isEmpty
          ? 'EGP'
          : _str(json['default_currency'] ?? json['defaultCurrency']),
      defaultVatRate: vat,
      bankName: _str(json['bank_name'] ?? json['bankName']),
      bankAccountNumber: _str(json['bank_account_number'] ?? json['bankAccountNumber']),
      bankIban: _str(json['bank_iban'] ?? json['bankIban']),
      instapayHandle: _str(json['instapay_handle'] ?? json['instapayHandle']),
      walletNumber: _str(json['wallet_number'] ?? json['walletNumber']),
      logoUrl: (json['logo_url'] ?? json['logoUrl']) as String?,
    );
  }

  /// camelCase payload for `PATCH /businesses/:id` (UpdateBusinessDto). Empty
  /// strings are sent as-is so the user can clear a field.
  Map<String, dynamic> toUpdatePayload() => <String, dynamic>{
        'name': name,
        'nameAr': nameAr,
        'ownerName': ownerName,
        'ownerNameAr': ownerNameAr,
        'taxNumber': taxNumber,
        'commercialRegister': commercialRegister,
        'phone': phone,
        'address': address,
        'defaultCurrency': defaultCurrency,
        'defaultVatRate': defaultVatRate,
        'bankName': bankName,
        'bankAccountNumber': bankAccountNumber,
        'bankIban': bankIban,
        'instapayHandle': instapayHandle,
        'walletNumber': walletNumber,
      };

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        nameAr,
        ownerName,
        ownerNameAr,
        taxNumber,
        commercialRegister,
        phone,
        email,
        address,
        defaultCurrency,
        defaultVatRate,
        bankName,
        bankAccountNumber,
        bankIban,
        instapayHandle,
        walletNumber,
        logoUrl,
      ];
}
