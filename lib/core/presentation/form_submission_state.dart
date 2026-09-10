/// Shared idle/submitting/failure/success shape for any simple form
/// cubit (sign in, sign up, forgot password, create customer, ...).
/// Lives in core, not inside a specific feature, since multiple
/// features' presentation layers depend on it.
sealed class FormSubmissionState {
  const FormSubmissionState();
}

class FormIdle extends FormSubmissionState {
  const FormIdle();
}

class FormSubmitting extends FormSubmissionState {
  const FormSubmitting();
}

class FormFailure extends FormSubmissionState {
  final String message;
  const FormFailure(this.message);
}

class FormSuccess extends FormSubmissionState {
  const FormSuccess();
}
