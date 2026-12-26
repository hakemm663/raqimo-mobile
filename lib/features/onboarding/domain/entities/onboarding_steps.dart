/// One guided first-step for a new business (GET /workspace/onboarding-steps).
/// The backend derives [status] live from DB state (not a stored percentage)
/// and writes the labels in both languages.
class OnboardingStep {
  const OnboardingStep({
    required this.key,
    required this.labelEn,
    required this.labelAr,
    required this.required,
    required this.status,
    this.module,
  });

  /// Stable step key (e.g. `add_logo`, `first_invoice`). Branch on this.
  final String key;
  final String labelEn;
  final String labelAr;

  /// Whether this step is needed to be considered onboarded.
  final bool required;

  /// Module this step belongs to, if any (e.g. `invoices`).
  final String? module;

  /// `pending` | `completed` | `skipped`.
  final String status;

  bool get isDone => status == 'completed';
  bool get isSkipped => status == 'skipped';
  bool get isPending => status == 'pending';
}

/// The full onboarding checklist for the active business.
class OnboardingSteps {
  const OnboardingSteps({
    required this.businessType,
    required this.status,
    required this.completionPercentage,
    required this.isFullyOnboarded,
    required this.steps,
    this.nextActionKey,
  });

  final String businessType;

  /// `not_started` | `in_progress` | `completed`.
  final String status;

  /// 0..100, computed by the backend.
  final int completionPercentage;
  final bool isFullyOnboarded;
  final List<OnboardingStep> steps;

  /// Key of the next pending step to nudge, or null when done.
  final String? nextActionKey;
}
