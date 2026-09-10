import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/entities/customer.dart';
import '../../domain/usecases/create_customer.dart';

/// Reuses the FormSubmissionState shape from the auth feature — same
/// idle/submitting/failure/success pattern, no reason to redefine it.
class CreateCustomerCubit extends Cubit<FormSubmissionState> {
  final CreateCustomer _createCustomer;
  Customer? _created;

  CreateCustomerCubit(this._createCustomer) : super(const FormIdle());

  Customer? get created => _created;

  Future<void> submit({required String name, String? phone, String? email}) async {
    emit(const FormSubmitting());
    final result = await _createCustomer(
      CreateCustomerParams(name: name, phone: phone, email: email),
    );
    result.fold(
      (Failure f) => emit(
        FormFailure(mapFailureToMessage(f, fallback: 'Could not save customer.')),
      ),
      (Customer customer) {
        _created = customer;
        emit(const FormSuccess());
      },
    );
  }
}
