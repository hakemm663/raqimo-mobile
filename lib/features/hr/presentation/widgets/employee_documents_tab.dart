import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../cubit/employee_cubit.dart';
import '../cubit/employee_state.dart';
import 'employee_section.dart';

/// Documents; a row opens the file through a short-lived server URL.
class EmployeeDocumentsTab extends StatelessWidget {
  const EmployeeDocumentsTab({required this.section, super.key});
  final Section<List<HrDocument>> section;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return employeeSectionBody<HrDocument>(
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
            _Row(doc: d),
          ],
        ]),
      ),
    );
  }
}

String _category(AppLocalizations l, String c) => switch (c) {
      'contract' => l.empDocContract,
      'id' => l.empDocId,
      'certificate' => l.empDocCertificate,
      _ => l.empDocOther,
    };

IconData _icon(String c) => switch (c) {
      'contract' => Icons.description_outlined,
      'id' => Icons.badge_outlined,
      'certificate' => Icons.workspace_premium_outlined,
      _ => Icons.insert_drive_file_outlined,
    };

class _Row extends StatelessWidget {
  const _Row({required this.doc});
  final HrDocument doc;

  Future<void> _open(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Either<Failure, String> r = await context.read<EmployeeCubit>().openDocumentUrl(doc.id);
    if (!context.mounted) return;
    await r.fold(
      (Failure f) async => AppSnackbar.error(context, failureText(l, f)),
      (String url) async {
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else if (context.mounted) {
          AppSnackbar.error(context, l.empDocOpenError);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqListRow(
      title: isolateText(doc.title),
      subtitle: '${_category(l, doc.category)} · ${formatDate(doc.createdAt)}',
      leading: RqIconTile(icon: _icon(doc.category), color: AppColors.brandBlue),
      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
      showChevron: false,
      onTap: () => _open(context),
    );
  }
}
