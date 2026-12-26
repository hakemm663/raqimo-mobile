import 'crm.dart';

/// Where the deals stand and which channels bring buyers. Counted by the
/// server for the whole business as of now, not for one period.
class SalesOverview {
  const SalesOverview({required this.stages, required this.sources, this.closingThisMonth = 0});
  final List<({DealStage stage, int count, double value})> stages;

  /// Most people first.
  final List<({String source, int people, double wonValue})> sources;
  final int closingThisMonth;

  bool get hasDeals => stages.any((s) => s.count > 0);
  double get wonFromSources => sources.fold(0, (double t, s) => t + s.wonValue);
}
