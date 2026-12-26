import 'crm.dart';

/// A business that buys: its people and deals are one account.
class Company {
  const Company({
    required this.id,
    required this.name,
    this.industry,
    this.website,
    this.phone,
    this.email,
    this.city,
    this.notes,
    this.people = 0,
    this.openDeals = 0,
    this.openValue = 0,
    this.wonValue = 0,
  });

  final String id;
  final String name;
  final String? industry;
  final String? website;
  final String? phone;
  final String? email;
  final String? city;
  final String? notes;

  /// Counted by the server for the list only.
  final int people;
  final int openDeals;
  final double openValue;
  final double wonValue;

  double get total => openValue + wonValue;
  bool get isQuiet => openDeals == 0 && wonValue == 0;

  bool matches(String q) =>
      <String?>[name, industry, city, website].any((String? s) => s?.toLowerCase().contains(q) ?? false);
}

/// Everything about one company.
class CompanyAccount {
  const CompanyAccount({required this.company, required this.people, required this.deals, required this.history});
  final Company company;
  final List<Contact> people;
  final List<Deal> deals;
  final List<CrmActivity> history;

  /// Who a new deal or call is with, when there is no doubt.
  Contact? get onlyPerson => people.length == 1 ? people.first : null;
}

/// What the form sends. Null is an empty field.
class CompanyDraft {
  const CompanyDraft({required this.name, this.industry, this.website, this.phone, this.email, this.city, this.notes});
  final String name;
  final String? industry;
  final String? website;
  final String? phone;
  final String? email;
  final String? city;
  final String? notes;
}

/// Most money first; companies without deals follow by name.
List<Company> companiesInOrder(Iterable<Company> all) => all.toList()
  ..sort((Company a, Company b) {
    final int byMoney = b.total.compareTo(a.total);
    return byMoney != 0 ? byMoney : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });

/// The biggest companies and their part of all company sales, 0 to 1. Empty
/// until two companies have deals: one alone is always 100%.
List<({Company company, double part})> biggestCompanies(List<Company> all, {int most = 3}) {
  final List<Company> buying = companiesInOrder(all.where((Company c) => c.total > 0));
  if (buying.length < 2) return const <({Company company, double part})>[];
  final double sum = buying.fold(0, (double n, Company c) => n + c.total);
  return <({Company company, double part})>[
    for (final Company c in buying.take(most)) (company: c, part: c.total / sum)
  ];
}

/// "nile.example" → a link that opens; null when it is not one.
Uri? websiteLink(String text) {
  final String t = text.trim();
  final Uri? uri = Uri.tryParse(t.contains('://') ? t : 'https://$t');
  return uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.contains('.') ? uri : null;
}
