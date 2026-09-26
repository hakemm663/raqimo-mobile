/// Currencies the backend accepts for a business's `defaultCurrency`
/// (mirrors the `CURRENCIES` enum in the API's business DTO). Kept in core
/// (CLAUDE.md §2) so any currency picker stays in sync with the server's
/// `@IsEnum(CURRENCIES)` validation instead of hardcoding a list per screen.
const List<String> kSupportedCurrencies = <String>[
  'EGP',
  'USD',
  'SAR',
  'AED',
  'EUR',
];

/// Human-readable label for each supported currency code.
const Map<String, String> kCurrencyLabels = <String, String>{
  'EGP': 'EGP — Egyptian Pound',
  'USD': 'USD — US Dollar',
  'SAR': 'SAR — Saudi Riyal',
  'AED': 'AED — UAE Dirham',
  'EUR': 'EUR — Euro',
};
