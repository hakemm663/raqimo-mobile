import 'package:flutter/material.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/widgets/hr_document_row.dart';
import '../../domain/entities/hr_file.dart';
import '../cubit/employee_cubit.dart';
import '../document_source.dart';

/// Scan or choose the paper, name it, send it.
Future<void> addEmployeeDocument(BuildContext context, EmployeeCubit cubit) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final HrFile? file = await pickHrFile(context);
  if (file == null || !context.mounted) return;
  final bool? saved = await RqSheet.show<bool>(
    context: context,
    title: l.empAddDocument,
    builder: (_) => DocumentForm(file: file, onSave: cubit.addDocument),
  );
  if ((saved ?? false) && context.mounted) AppSnackbar.success(context, l.empDocSaved);
}

/// Stays open until the server has the paper, so a scan is not lost to a bad line.
@visibleForTesting
class DocumentForm extends StatefulWidget {
  const DocumentForm({required this.file, required this.onSave, super.key});
  final HrFile file;
  final Future<Failure?> Function(NewHrDocument document) onSave;

  @override
  State<DocumentForm> createState() => _DocumentFormState();
}

class _DocumentFormState extends State<DocumentForm> {
  final TextEditingController _title = TextEditingController();
  String _category = 'contract';
  DateTime? _expires;
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Failure? failure = await widget
        .onSave(NewHrDocument(title: _title.text, category: _category, file: widget.file, expiresOn: _expires));
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    final String size = formatNumber((widget.file.bytes.length / (1024 * 1024) * 10).ceil() / 10);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqListRow(
        leading: RqIconTile(
          icon: widget.file.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
          color: AppColors.positive,
        ),
        title: widget.file.isPdf ? l.empDocReadyPdf(size) : l.empDocReadyPhoto(size),
        subtitle: l.empDocNotKept,
      ),
      gap,
      RqField(
        controller: _title,
        label: l.empDocTitle,
        inputFormatters: maxLength(120),
        onChanged: (_) => setState(() {}),
      ),
      gap,
      RqSelect<String>(
        label: l.empDocKind,
        sheetTitle: l.empDocKind,
        value: _category,
        onChanged: (String? v) => setState(() => _category = v ?? _category),
        options: <RqSelectOption<String>>[
          for (final String c in const <String>['contract', 'id', 'certificate', 'other'])
            RqSelectOption<String>(value: c, label: hrDocumentKind(l, c)),
        ],
      ),
      gap,
      RqDatePicker(
        label: l.empDocExpires,
        initialDate: _expires,
        valueLabel: _expires == null ? null : formatDate(_expires!),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
        doneLabel: l.close,
        onChanged: (DateTime d) => setState(() => _expires = d),
      ),
      const SizedBox(height: AppSpacing.lg),
      if (_failure case final Failure f) RqInlineError(failureText(l, f)),
      RqButton.primary(
        label: l.save,
        loading: _busy,
        onPressed: _busy || _title.text.trim().isEmpty ? null : _save,
      ),
    ]);
  }
}
