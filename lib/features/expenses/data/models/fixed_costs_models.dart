import '../../domain/entities/fixed_costs.dart';

double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

RegularCosts regularCostsFromJson(Map<String, dynamic> j) => RegularCosts(
      <RegularCost>[
        for (final dynamic r in j['items'] as List<dynamic>? ?? const <dynamic>[])
          _cost((r as Map<dynamic, dynamic>).cast<String, dynamic>()),
      ],
      _d(j['monthlyTotal']) ?? 0,
    );

RegularCost _cost(Map<String, dynamic> j) => RegularCost(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      category: j['category'] as String? ?? 'Other',
      amount: _d(j['amount'])!,
      frequency: CostFrequency.of(j['frequency'] as String?),
      start: DateTime.parse(j['start_date'] as String),
      next: DateTime.parse(j['next_run_date'] as String),
      remindDays: (j['remind_days'] as num?)?.toInt() ?? 0,
      status: CostStatus.values.firstWhere((CostStatus s) => s.name == j['status'], orElse: () => CostStatus.active),
      recorded: (j['occurrences'] as num?)?.toInt() ?? 0,
    );

PayrollLine payrollLineFromJson(Map<String, dynamic> j) => PayrollLine(
      employeeId: j['employeeId'] as String,
      name: j['fullName'] as String? ?? '—',
      job: j['jobTitle'] as String?,
      salary: _d(j['baseSalary']),
      gross: _d(j['gross']),
      deductions: _d(j['deductions']) ?? 0,
      net: _d(j['net']),
      paidAt: DateTime.tryParse(j['paidAt'] as String? ?? ''),
    );
