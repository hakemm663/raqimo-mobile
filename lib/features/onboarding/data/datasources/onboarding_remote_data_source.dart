import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/onboarding_steps.dart';

abstract interface class OnboardingRemoteDataSource {
  /// GET /workspace/onboarding-steps — the live, personalized checklist.
  Future<OnboardingSteps> getSteps();

  /// POST /workspace/onboarding-steps/{key}/skip — hide a step the owner has
  /// chosen to skip. Returns the refreshed checklist.
  Future<OnboardingSteps> skipStep(String key);
}

class OnboardingRemoteDataSourceImpl implements OnboardingRemoteDataSource {
  const OnboardingRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  OnboardingSteps _parse(dynamic data) {
    final Map<String, dynamic> j = unwrapObject(data);
    final List<dynamic> raw = j['steps'] as List<dynamic>? ?? const <dynamic>[];
    return OnboardingSteps(
      businessType: (j['businessType'] ?? 'other') as String,
      status: (j['onboardingStatus'] ?? 'not_started') as String,
      completionPercentage: (j['completionPercentage'] as num?)?.toInt() ?? 0,
      isFullyOnboarded: j['isFullyOnboarded'] as bool? ?? false,
      nextActionKey: j['nextAction'] as String?,
      steps: raw.map((dynamic e) {
        final Map<String, dynamic> m = (e as Map).cast<String, dynamic>();
        final String labelEn = (m['labelEn'] ?? '') as String;
        return OnboardingStep(
          key: (m['key'] ?? '') as String,
          labelEn: labelEn,
          labelAr: (m['labelAr'] ?? labelEn) as String,
          required: m['required'] as bool? ?? false,
          module: m['module'] as String?,
          status: (m['status'] ?? 'pending') as String,
        );
      }).toList(growable: false),
    );
  }

  @override
  Future<OnboardingSteps> getSteps() async =>
      _parse(await _client.get('/workspace/onboarding-steps'));

  @override
  Future<OnboardingSteps> skipStep(String key) async {
    await _client.post('/workspace/onboarding-steps/$key/skip');
    // The skip response may be thin; re-read the canonical checklist.
    return getSteps();
  }
}
