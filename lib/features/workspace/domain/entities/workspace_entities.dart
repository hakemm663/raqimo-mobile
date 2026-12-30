// Business OS entities (pure Dart — no Flutter imports in the domain layer).
export '../../../attendance/domain/entities/attendance_day.dart';

enum WorkRole { owner, admin, accountant, viewer, sales, courier, staff, cashier }

WorkRole workRoleFrom(String? v) => WorkRole.values.firstWhere((r) => r.name == v, orElse: () => WorkRole.viewer);

class WorkspaceAccess {
  const WorkspaceAccess({
    required this.role,
    required this.businessName,
    required this.modules,
    required this.writable,
    this.displayName,
    this.hasGeofence = false,
    this.businessType,
  });
  final WorkRole role;
  final String? businessName;
  final String? displayName;
  final Set<String> modules;
  final Set<String> writable;
  final bool hasGeofence;

  /// The business type string from GET /workspace/context (business.type).
  /// Matches the [type] parameter of homeCardsFor(). Null when the backend
  /// omits it. Never used for role-gating — use can()/canWrite() for that.
  final String? businessType;

  // --- Module-based API (use these for navigation; never hard-code roles) ---

  /// Whether the signed-in user has access to [module].
  /// Example: access.can('work') — true when the work module is active.
  bool can(String module) => modules.contains(module);

  /// Whether the signed-in user may write to [module].
  bool canWrite(String module) => writable.contains(module);

  // --- Role-derived helpers (kept for backward compatibility) ---
  bool get isManager => role == WorkRole.owner || role == WorkRole.admin;
  bool get isEmployee => switch (role) {
        WorkRole.sales || WorkRole.courier || WorkRole.staff || WorkRole.cashier => true,
        WorkRole.owner || WorkRole.admin || WorkRole.accountant || WorkRole.viewer => false,
      };

  /// Sells at the counter. A cashier always does, as on the web, even in a
  /// business whose type starts without the cashier module.
  bool get hasTill => role == WorkRole.cashier || can('pos');

  /// Checks what the cashiers sold. Counter sales are orders.
  bool get reviewsTill => isManager && (can('pos') || can('orders'));

  /// What Raqimo does by itself, and the business seen live.
  bool get managesWorkflows => isManager && can('workflows');

  /// The customer inbox goes by role, as on the web: no business type starts
  /// with the social module.
  bool get answersChats => isManager || role == WorkRole.sales;
  bool get seesChats => answersChats || can('social') || can('crm');

  /// Reads the comments and results of the pages, as the server allows it.
  bool get seesPosts => answersChats || role == WorkRole.viewer || role == WorkRole.accountant;

  /// What the ads cost and brought.
  bool get seesAds => isManager || role == WorkRole.accountant;

  /// The accounts: the server refuses everybody else.
  bool get seesBooks => isManager || role == WorkRole.accountant;
  bool get seesFinance => !isEmployee && can('reports');

  // --- Navigation helpers (signature for the navigation layer to use) ---

  /// Returns true when a tab or action is visible to this user.
  /// Pass the module key the backend returns in GET /workspace/context.
  /// Examples: showsTab('work'), showsTab('deliveries'), showsTab('hr').
  /// Navigation must call this, never check [role] directly.
  bool showsTab(String moduleKey) => can(moduleKey);

  /// Returns true when the user may trigger a write action on [moduleKey].
  /// Example: showsCreate('invoices') — false for viewer role.
  bool showsCreate(String moduleKey) => canWrite(moduleKey);
}

class TodayCounters {
  const TodayCounters(this.values);
  final Map<String, int> values;
  int? operator [](String key) => values[key];
}

class WorkTask {
  const WorkTask({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    this.dueDate,
    this.projectName,
    this.assigneeId,
  });
  final String id;
  final String title;
  final String status;
  final String priority;
  final DateTime? dueDate;
  final String? projectName;
  final String? assigneeId;
  bool get isDone => status == 'done';
}

class Delivery {
  const Delivery({
    required this.id,
    required this.status,
    this.recipientName,
    this.recipientPhone,
    this.address,
    this.city,
    this.destLat,
    this.destLng,
    this.orderNumber,
    this.failureReason,
    this.trackingUrl,
    this.courierId,
    this.etaMinutes,
    this.arrivedAt,
    this.lastLat,
    this.lastLng,
    this.courierSeenAt,
    this.customerPinned = false,
    this.courierName,
    this.cashCollected,
  });
  final String id;
  final String status;
  final String? recipientName;
  final String? recipientPhone;
  final String? address;
  final String? city;
  final double? destLat;
  final double? destLng;
  final String? orderNumber;
  final String? failureReason;
  final String? trackingUrl;
  final String? courierId;

  /// Named by the list only, not by the answer to a change.
  final String? courierName;

  /// What the customer handed to the courier. A note for the office: the
  /// payment itself is recorded on the invoice.
  final double? cashCollected;

  /// Estimated minutes to destination — only shown when [courierSeenAt] is recent.
  final int? etaMinutes;

  /// When the courier arrived at the destination. Stale when not today.
  final DateTime? arrivedAt;

  /// Courier's last reported latitude.
  final double? lastLat;

  /// Courier's last reported longitude.
  final double? lastLng;

  /// When the courier's location was last seen — used to gate ETA display.
  final DateTime? courierSeenAt;

  /// The customer set the destination from the tracking link.
  final bool customerPinned;

  /// Minutes left worth showing: the courier was seen in the last 10 minutes and the
  /// answer is believable for one trip. A wrong position gives thousands of minutes.
  int? freshEta(DateTime now) {
    final int? eta = etaMinutes;
    final DateTime? seen = courierSeenAt;
    if (eta == null || seen == null || eta > maxEtaMinutes) return null;
    return now.difference(seen).inMinutes <= 10 ? eta : null;
  }

  static const int maxEtaMinutes = 240;

  bool get onTheWay => status == 'picked_up' || status == 'in_transit';
  bool get isOpen => !(status == 'delivered' || status == 'cancelled' || status == 'failed');
}

class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.userId,
    required this.kind,
    required this.start,
    required this.end,
    required this.status,
    this.reason,
    this.employeeName,
  });
  final String id;
  final String userId;
  final String kind;
  final DateTime start;
  final DateTime end;
  final String status;
  final String? reason;

  /// Set on manager lists (whose request it is).
  final String? employeeName;
  int get days => end.difference(start).inDays + 1;
}

class TeamMember {
  const TeamMember(
      {required this.userId,
      required this.role,
      this.name,
      this.email,
      this.jobTitle,
      this.employeeCode,
      this.department});
  final String userId;
  final WorkRole role;
  final String? name;
  final String? email;
  final String? jobTitle;
  final String? employeeCode;
  final String? department;
  String get label => (name?.isNotEmpty ?? false) ? name! : (email ?? '—');
}

class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat;
  final double lng;
}

/// The signed-in person's HR record (null fields when not set by the manager).
class EmployeeProfile {
  const EmployeeProfile({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.email,
    required this.annualLeaveDays,
    required this.sickLeaveDays,
    this.phone,
    this.jobTitle,
    this.department,
    this.shiftName,
    this.shiftStart,
    this.shiftEnd,
  });
  final String id;
  final String employeeCode;
  final String fullName;
  final String email;
  final String? phone;
  final String? jobTitle;
  final String? department;
  final String? shiftName;
  final String? shiftStart;
  final String? shiftEnd;
  final double annualLeaveDays;
  final double sickLeaveDays;
}

class HrDocument {
  const HrDocument(
      {required this.id, required this.title, required this.category, required this.createdAt, this.expiresOn});
  final String id;
  final String title;
  final String category;
  final DateTime createdAt;

  /// The last day the paper itself is good, such as an ID.
  final DateTime? expiresOn;
}

/// What a manager wrote about someone's work in one [period], in their words.
class HrReview {
  const HrReview({
    required this.id,
    required this.period,
    required this.rating,
    required this.createdAt,
    this.strengths,
    this.improvements,
  });
  final String id;
  final String period;

  /// 1 to 5.
  final int rating;
  final String? strengths;
  final String? improvements;
  final DateTime createdAt;
}

class HrGoal {
  const HrGoal(
      {required this.id,
      required this.title,
      required this.progress,
      required this.status,
      this.description,
      this.dueDate});
  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final int progress;
  final String status;
}

/// Everything on the "My HR" screen. [profile] is null until a manager adds the person.
class MyHr {
  const MyHr(
      {this.profile,
      this.documents = const <HrDocument>[],
      this.goals = const <HrGoal>[],
      this.reviews = const <HrReview>[]});
  final EmployeeProfile? profile;
  final List<HrDocument> documents;
  final List<HrGoal> goals;
  final List<HrReview> reviews;
}
