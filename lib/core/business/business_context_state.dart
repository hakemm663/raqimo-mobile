part of 'business_context.dart';

sealed class BusinessContextState extends Equatable {
  const BusinessContextState();
  @override
  List<Object?> get props => [];
}

class BusinessContextInitial extends BusinessContextState {
  const BusinessContextInitial();
}

class BusinessContextLoading extends BusinessContextState {
  const BusinessContextLoading();
}

class BusinessContextLoaded extends BusinessContextState {
  const BusinessContextLoaded({
    required this.businessId,
    required this.businessName,
    required this.allBusinesses,
  });
  final String businessId;
  final String businessName;
  final List<BusinessSummary> allBusinesses;

  BusinessContextLoaded copyWith({String? businessId, String? businessName}) =>
      BusinessContextLoaded(
        businessId: businessId ?? this.businessId,
        businessName: businessName ?? this.businessName,
        allBusinesses: allBusinesses,
      );

  @override
  List<Object?> get props => [businessId, businessName];
}

class BusinessContextError extends BusinessContextState {
  const BusinessContextError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class BusinessSummary extends Equatable {
  const BusinessSummary({required this.id, required this.name, this.currencyCode = 'EGP'});
  final String id;
  final String name;
  final String currencyCode;

  factory BusinessSummary.fromJson(Map<String, dynamic> json) => BusinessSummary(
        id: json['id'] as String,
        name: json['name'] as String,
        currencyCode: (json['currency_code'] as String?) ?? 'EGP',
      );

  @override
  List<Object?> get props => [id];
}
