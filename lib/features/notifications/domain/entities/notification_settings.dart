/// The 8 notification types the backend can emit (API contract §D).
///
/// These match the `notifications_type_check` DB CHECK constraint —
/// no other value will ever arrive. All text is bilingual and emoji-free.
enum NotificationType {
  invoiceViewed('invoice_viewed'),
  paymentReceived('payment_received'),
  overdueAlert('overdue_alert'),
  installmentDue('installment_due'),
  subscriptionActivated('subscription_activated'),
  accountHealth('account_health'),
  invoiceCreated('invoice_created'),
  overdueDigest('overdue_digest');

  const NotificationType(this.value);

  /// Backend/DB string value.
  final String value;

  static NotificationType? fromValue(String v) {
    for (final t in NotificationType.values) {
      if (t.value == v) return t;
    }
    return null;
  }

  String get labelEn => switch (this) {
        NotificationType.invoiceViewed => 'Invoice Viewed',
        NotificationType.paymentReceived => 'Payment Received',
        NotificationType.overdueAlert => 'Overdue Alerts',
        NotificationType.installmentDue => 'Instalment Due',
        NotificationType.subscriptionActivated => 'Subscription Activated',
        NotificationType.accountHealth => 'Account Health',
        NotificationType.invoiceCreated => 'Invoice Created',
        NotificationType.overdueDigest => 'Overdue Digest',
      };

  String get labelAr => switch (this) {
        NotificationType.invoiceViewed => 'تمت مشاهدة الفاتورة',
        NotificationType.paymentReceived => 'تم استلام دفعة',
        NotificationType.overdueAlert => 'تنبيهات التأخر',
        NotificationType.installmentDue => 'موعد قسط',
        NotificationType.subscriptionActivated => 'تفعيل الاشتراك',
        NotificationType.accountHealth => 'صحة الحساب',
        NotificationType.invoiceCreated => 'فاتورة جديدة',
        NotificationType.overdueDigest => 'ملخص المتأخرات',
      };
}

/// Snapshot of the user's notification preferences (local only — persisted
/// via [LocalSettingsStore] / SharedPreferences).
///
/// [osPermissionGranted] reflects what the OS told us — it cannot be
/// changed from inside the app; the UI should deep-link to OS Settings
/// when it is false and the user tries to turn notifications on.
class NotificationSettings {
  const NotificationSettings({
    required this.masterEnabled,
    required this.typeToggles,
    required this.osPermissionGranted,
  });

  /// Master on/off. When false, the FCM token is unregistered.
  final bool masterEnabled;

  /// Per-type on/off. All default to true.
  final Map<NotificationType, bool> typeToggles;

  /// Whether the OS has granted notification permission to this app.
  final bool osPermissionGranted;

  bool isTypeEnabled(NotificationType type) => typeToggles[type] ?? true;

  NotificationSettings copyWith({
    bool? masterEnabled,
    Map<NotificationType, bool>? typeToggles,
    bool? osPermissionGranted,
  }) =>
      NotificationSettings(
        masterEnabled: masterEnabled ?? this.masterEnabled,
        typeToggles: typeToggles ?? this.typeToggles,
        osPermissionGranted: osPermissionGranted ?? this.osPermissionGranted,
      );
}
