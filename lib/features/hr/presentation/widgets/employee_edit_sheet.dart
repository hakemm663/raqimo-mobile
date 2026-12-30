import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart' show Either;
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/shift.dart';

/// Opens the edit form for a manager and returns the fields to save, or null.
Future<EmployeeFields?> showEmployeeEditSheet(
        BuildContext context, Employee e, Future<Either<Failure, List<Shift>>> Function() shifts) =>
    RqSheet.show<EmployeeFields>(
      context: context,
      title: AppLocalizations.of(context)!.empEditTitle,
      builder: (BuildContext ctx) => _EmployeeEditForm(employee: e, shifts: shifts),
    );

class _EmployeeEditForm extends StatefulWidget {
  const _EmployeeEditForm({required this.employee, required this.shifts});
  final Employee employee;
  final Future<Either<Failure, List<Shift>>> Function() shifts;

  @override
  State<_EmployeeEditForm> createState() => _EmployeeEditFormState();
}

class _EmployeeEditFormState extends State<_EmployeeEditForm> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _jobTitle;
  late final TextEditingController _department;
  late final TextEditingController _annual;
  late final TextEditingController _sick;
  String? _employmentType;
  String? _workMode;
  DateTime? _startDate;
  bool _nameError = false;

  /// Null while they load, or when they could not: the shift then stays as it is.
  List<Shift>? _shifts;
  late String? _shiftId = widget.employee.shiftId;

  Future<void> _loadShifts() async {
    final Either<Failure, List<Shift>> r = await widget.shifts();
    if (mounted) setState(() => _shifts = r.toNullable());
  }

  @override
  void initState() {
    super.initState();
    final Employee e = widget.employee;
    _name = TextEditingController(text: e.fullName);
    _phone = TextEditingController(text: e.phone ?? '');
    _jobTitle = TextEditingController(text: e.jobTitle ?? '');
    _department = TextEditingController(text: e.department ?? '');
    _annual = TextEditingController(text: e.annualLeaveDays == null ? '' : _n(e.annualLeaveDays!));
    _sick = TextEditingController(text: e.sickLeaveDays == null ? '' : _n(e.sickLeaveDays!));
    _employmentType = e.employmentType;
    _workMode = e.workMode;
    _startDate = e.startDate;
    unawaited(_loadShifts());
  }

  static String _n(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _jobTitle.dispose();
    _department.dispose();
    _annual.dispose();
    _sick.dispose();
    super.dispose();
  }

  void _submit() {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    Navigator.of(context).pop(EmployeeFields(
      fullName: _name.text,
      phone: _phone.text,
      jobTitle: _jobTitle.text,
      department: _department.text,
      employmentType: _employmentType,
      workMode: _workMode,
      startDate: _startDate,
      annualLeaveDays: double.tryParse(_annual.text.trim()),
      sickLeaveDays: double.tryParse(_sick.text.trim()),
      shift: _shiftId == widget.employee.shiftId ? null : (id: _shiftId),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqField(
        controller: _name,
        label: l.empFieldName,
        errorText: _nameError ? l.empFieldName : null,
        textInputAction: TextInputAction.next,
        onChanged: (_) {
          if (_nameError) setState(() => _nameError = false);
        },
      ),
      gap,
      RqField(controller: _phone, label: l.empFieldPhone, keyboardType: TextInputType.phone),
      gap,
      RqField(controller: _jobTitle, label: l.empFieldJobTitle),
      gap,
      RqField(controller: _department, label: l.empFieldDepartment),
      gap,
      RqSelect<String>(
        label: l.empFieldEmploymentType,
        sheetTitle: l.empFieldEmploymentType,
        value: _employmentType,
        onChanged: (String? v) => setState(() => _employmentType = v),
        options: <RqSelectOption<String>>[
          RqSelectOption<String>(value: 'full_time', label: l.empTypeFullTime),
          RqSelectOption<String>(value: 'part_time', label: l.empTypePartTime),
          RqSelectOption<String>(value: 'contract', label: l.empTypeContract),
          RqSelectOption<String>(value: 'intern', label: l.empTypeIntern),
        ],
      ),
      gap,
      RqSelect<String>(
        label: l.empFieldWorkMode,
        sheetTitle: l.empFieldWorkMode,
        value: _workMode,
        onChanged: (String? v) => setState(() => _workMode = v),
        options: <RqSelectOption<String>>[
          RqSelectOption<String>(value: 'onsite', label: l.empModeOnsite),
          RqSelectOption<String>(value: 'remote', label: l.empModeRemote),
          RqSelectOption<String>(value: 'hybrid', label: l.empModeHybrid),
        ],
      ),
      gap,
      RqSelect<String>(
        label: l.empShift,
        sheetTitle: l.empShift,
        enabled: _shifts != null,
        hint: widget.employee.shiftName ?? l.empNoShift,
        value: _shifts == null ? null : _shiftId ?? '',
        onChanged: (String? v) => setState(() => _shiftId = v == null || v.isEmpty ? null : v),
        options: <RqSelectOption<String>>[
          RqSelectOption<String>(value: '', label: l.empNoShift),
          for (final Shift s in _shifts ?? const <Shift>[])
            RqSelectOption<String>(
                value: s.id, label: '${isolateText(s.name)} · ${formatClock(s.start)} – ${formatClock(s.end)}'),
        ],
      ),
      gap,
      RqDatePicker(
        label: l.empFieldStartDate,
        initialDate: _startDate,
        valueLabel: _startDate == null
            ? null
            : '${_startDate!.year}-${_startDate!.month.toString().padLeft(2, '0')}-${_startDate!.day.toString().padLeft(2, '0')}',
        firstDate: DateTime(2000),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        doneLabel: l.close,
        onChanged: (DateTime d) => setState(() => _startDate = d),
      ),
      gap,
      Row(children: <Widget>[
        Expanded(
          child: RqField(
            controller: _annual,
            label: l.empFieldAnnualLeave,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: RqField(
            controller: _sick,
            label: l.empFieldSickLeave,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          ),
        ),
      ]),
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(label: l.save, onPressed: _submit),
    ]);
  }
}
