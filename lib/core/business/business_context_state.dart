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

// BusinessSummary now lives in domain/entities/business.dart and is re-exported
// by business_context.dart.
