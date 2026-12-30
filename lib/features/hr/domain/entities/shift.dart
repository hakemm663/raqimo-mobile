/// The working hours people are put on. Times are wall-clock "HH:mm", as the
/// server keeps them; days count from 0, Sunday, to 6, Saturday.
class Shift {
  const Shift({
    required this.name,
    required this.start,
    required this.end,
    required this.workDays,
    this.graceMinutes = 10,
    this.id = '',
  });

  /// Empty until the server has saved it.
  final String id;
  final String name;
  final String start;
  final String end;
  final Set<int> workDays;

  /// How late someone may come before the day counts as late.
  final int graceMinutes;

  bool get isNew => id.isEmpty;

  /// Ends on the next day, such as 18:00 to 02:00.
  bool get overnight => end.compareTo(start) <= 0;
}
