import '../../l10n/app_localizations.dart';
import 'failures.dart';

/// What a person reads when [failure] happens, in the app's language.
///
/// Known server codes get our own words. Other business rules show the text the
/// API wrote for people. Everything else, technical errors included, becomes
/// one plain sentence: never a class name or a driver message.
String failureText(AppLocalizations l, Failure failure) => switch (failure) {
      NetworkFailure() => l.errorOffline,
      ServerFailure(:final String? code, :final String? userMessage) => switch (code) {
          'module_not_for_type' => l.notForTypeBody,
          'stock_held' => l.errorStockHeld,
          'approval_answered' => l.errorApprovalAnswered,
          'approval_expired' => l.errorApprovalExpired,
          'remote_not_allowed' => l.errorRemoteNotAllowed,
          'location_required' => l.errorLocationRequired,
          'outside_geofence' => l.errorOutsideWorkplace,
          'already_on_shift' => l.errorAlreadyClockedIn,
          'not_on_shift' => l.errorNotClockedIn,
          'already_on_break' => l.errorAlreadyOnBreak,
          'not_on_break' => l.errorNotOnBreak,
          'attendance_closed' => l.errorAttendanceClosed,
          'accounting_not_ready' => l.errorBooksNotReady,
          'books_off' => l.errorBooksOff,
          'books_role' => l.accRole,
          'month_not_over' => l.errorMonthNotOver,
          'books_problems' => l.errorBooksProblems,
          'year_locked' => l.errorYearLocked,
          'journal_changed' => l.errorJournalChanged,
          _ => userMessage ?? l.errorTryAgain,
        },
      _ => l.errorTryAgain,
    };
