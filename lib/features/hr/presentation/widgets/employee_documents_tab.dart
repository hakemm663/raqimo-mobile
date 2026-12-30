import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;
import '../../../../core/utils/web_link.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/widgets/hr_document_row.dart';
import '../cubit/employee_cubit.dart';
import '../cubit/employee_state.dart';
import 'add_document_sheet.dart';
import 'employee_section.dart';

/// Documents; a row opens the file through a link the server makes for this once.
class EmployeeDocumentsTab extends StatelessWidget {
  const EmployeeDocumentsTab({required this.section, required this.canAdd, super.key});
  final Section<List<HrDocument>> section;
  final bool canAdd;

  Future<void> _open(BuildContext context, String id) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Either<Failure, String> r = await context.read<EmployeeCubit>().openDocumentUrl(id);
    if (!context.mounted) return;
    await r.fold(
      (Failure f) async => AppSnackbar.error(context, failureText(l, f)),
      (String url) async {
        final bool ok = await openWebLink(url);
        if (!ok && context.mounted) AppSnackbar.error(context, l.empDocOpenError);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (canAdd) ...<Widget>[
        RqButton.secondary(
          label: l.empAddDocument,
          icon: Icons.document_scanner_outlined,
          onPressed: () => addEmployeeDocument(context, context.read<EmployeeCubit>()),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      employeeSectionBody<HrDocument>(
        context,
        section,
        emptyText: l.empNoDocuments,
        retryTab: EmployeeTab.documents,
        isEmpty: (List<HrDocument> v) => v.isEmpty,
        content: (List<HrDocument> v) => RqCard(
          padding: EdgeInsets.zero,
          child: Column(children: <Widget>[
            for (final (int i, HrDocument d) in v.indexed) ...<Widget>[
              if (i > 0) const RqRowDivider(),
              HrDocumentRow(d, onTap: () => _open(context, d.id)),
            ],
          ]),
        ),
      ),
    ]);
  }
}
