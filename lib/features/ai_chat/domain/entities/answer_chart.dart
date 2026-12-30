/// Bars under an answer. The server reads the numbers from the database; the
/// model never writes them.
class AnswerChart {
  const AnswerChart({required this.id, required this.title, required this.isMoney, required this.points});
  final String id;
  final String title;

  /// Otherwise the numbers count things.
  final bool isMoney;
  final List<({String label, double value})> points;

  /// The longest bar; 1 when every value is 0.
  double get top => points.fold<double>(0, (double m, ({String label, double value}) p) {
        final double v = p.value.abs();
        return v > m ? v : m;
      });

  /// How much of the width the bar of [value] takes, from 0 to 1.
  double share(double value) => top == 0 ? 0 : value.abs() / top;
}

/// The `charts` of an answer. What this version cannot draw is left out: an
/// answer never fails because of its chart.
List<AnswerChart> answerCharts(Object? raw) => <AnswerChart>[
      if (raw is List<dynamic>)
        for (final Map<dynamic, dynamic> c in raw.whereType<Map<dynamic, dynamic>>())
          if (c['type'] == 'bar')
            if (_points(c['points']) case final List<({String label, double value})> p when p.length > 1)
              AnswerChart(
                  id: '${c['id'] ?? 'chart'}', title: '${c['title'] ?? ''}', isMoney: c['unit'] != 'count', points: p),
    ];

List<({String label, double value})> _points(Object? raw) => <({String label, double value})>[
      if (raw is List<dynamic>)
        for (final Map<dynamic, dynamic> p in raw.whereType<Map<dynamic, dynamic>>())
          if (p case {'label': final String label, 'value': final num value}) (label: label, value: value.toDouble()),
    ];
