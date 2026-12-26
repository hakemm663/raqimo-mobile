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
  List<Object?> get props => [businessId, businessName, allBusinesses];
}

/// Signed in, but the account belongs to no business yet.
class BusinessContextEmpty extends BusinessContextState {
  const BusinessContextEmpty();
}

class BusinessContextError extends BusinessContextState {
  const BusinessContextError(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

// BusinessSummary now lives in domain/entities/business.dart and is re-exported
// by business_context.dart.
