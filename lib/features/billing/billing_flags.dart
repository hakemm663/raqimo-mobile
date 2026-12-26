/// Build-time switch for in-app plan purchase.
///
/// Default is OFF (hidden): store builds (App Store / Play) must not offer a
/// web/Paymob purchase flow, per store policy. The current plan and its
/// entitlements stay fully readable either way — only the "upgrade / buy"
/// path is gated.
///
/// Enable for non-store builds with:
///   flutter build ... --dart-define=ENABLE_PLAN_PURCHASE=true
/// or via a dart_defines file (see dart_defines.*.example.json).
const bool kPlanPurchaseEnabled =
    bool.fromEnvironment('ENABLE_PLAN_PURCHASE', defaultValue: false);
